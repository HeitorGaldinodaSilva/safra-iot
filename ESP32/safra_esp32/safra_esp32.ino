/*
  Safra - ESP32 + DHT11  ->  Wi-Fi  ->  API Safra (POST /api/leituras)
                                    ->  ThingSpeak (MQTT, mantem as telas atuais)

  - Envia para a API a cada INTERVALO_API_MS (5 s) identificando o dispositivo (device_id)
    Isso permite que o site detecte "Offline" em ~10 s depois de desconectar o ESP32.
  - Continua publicando no ThingSpeak a cada INTERVALO_THINGSPEAK_MS (20 s, limite do plano gratuito)
    (best effort: se falhar, nao derruba a API e nao atrasa os envios da API)
  - Nenhum laco infinito: falha de sensor, Wi-Fi, MQTT ou API nao trava o ESP32
  - Credenciais ficam em arduino_secrets.h (NAO vai para o GitHub)

  Bibliotecas: DHT sensor library (Adafruit), Adafruit Unified Sensor, PubSubClient
*/
#include <WiFi.h>
#include <WiFiClientSecure.h>
#include <HTTPClient.h>
#include <PubSubClient.h>
#include <DHT.h>
#include "arduino_secrets.h"

#define DHT_PIN  4
#define DHT_TYPE DHT11

const unsigned long INTERVALO_API_MS         = 5000UL;    // envio para a API (site em tempo real)
const unsigned long INTERVALO_THINGSPEAK_MS  = 20000UL;   // >= 15 s (limite do ThingSpeak gratuito)
const unsigned long ESPERA_THINGSPEAK_FALHA  = 60000UL;   // se o ThingSpeak falhar, so tenta de novo apos 60 s
const int LEITURA_TENTATIVAS = 2;                         // tentativas se o sensor falhar
const unsigned long ESPERA_ENTRE_TENTATIVAS_MS = 1200UL;  // DHT11 precisa de >= 1 s entre leituras
const int MAX_CICLOS_COM_FALHA = 60;                      // 60 ciclos de 5 s (~5 min) sem enviar a API -> reinicia

const char* mqttServer = "mqtt3.thingspeak.com";
const int   mqttPort   = 1883;

DHT dht(DHT_PIN, DHT_TYPE);
WiFiClient espClient;
PubSubClient mqtt(espClient);

unsigned long ultimaColeta = 0;
unsigned long ultimoThingSpeak = 0;
unsigned long esperaThingSpeakMs = 0;   // 0 = publica ja na primeira leitura
int ciclosComFalha = 0;

bool conectarWiFi(unsigned long timeoutMs = 15000) {
  if (WiFi.status() == WL_CONNECTED) return true;

  Serial.printf("[WiFi] Conectando em \"%s\"", SECRET_SSID);
  WiFi.mode(WIFI_STA);
  WiFi.disconnect();
  WiFi.begin(SECRET_SSID, SECRET_PASS);

  unsigned long inicio = millis();
  while (WiFi.status() != WL_CONNECTED && millis() - inicio < timeoutMs) {
    delay(500);
    Serial.print(".");
  }
  Serial.println();

  if (WiFi.status() == WL_CONNECTED) {
    Serial.print("[WiFi] Conectado. IP do ESP32: ");
    Serial.println(WiFi.localIP());
    return true;
  }
  Serial.println("[WiFi] Sem conexao. Tento de novo no proximo ciclo.");
  return false;
}

bool lerSensor(float &temperatura, float &umidade) {
  for (int i = 1; i <= LEITURA_TENTATIVAS; i++) {
    float u = dht.readHumidity();
    float t = dht.readTemperature();
    if (!isnan(t) && !isnan(u) && !(t == 0 && u == 0)) {
      temperatura = t;
      umidade = u;
      return true;
    }
    Serial.printf("[DHT] Falha na leitura (tentativa %d/%d)\n", i, LEITURA_TENTATIVAS);
    delay(ESPERA_ENTRE_TENTATIVAS_MS);
  }
  return false;
}

// Envio principal: API do Safra
bool enviarParaApi(float temperatura, float umidade) {
  char corpo[128];
  snprintf(corpo, sizeof(corpo),
           "{\"device_id\":\"%s\",\"temperatura\":%.1f,\"umidade\":%.1f}",
           SECRET_DEVICE_ID, temperatura, umidade);

  // Na nuvem a API usa HTTPS (https://...). Em rede local continua valendo http://IP:8000/...
  WiFiClient clientePlano;
  WiFiClientSecure clienteSeguro;
  const bool usaHttps = String(SECRET_API_URL).startsWith("https://");
  // setInsecure(): criptografa, mas nao valida o certificado (simples para a demo).
  // Para validar de verdade, troque por clienteSeguro.setCACert(<certificado raiz em PEM>).
  if (usaHttps) clienteSeguro.setInsecure();

  HTTPClient http;
  http.setTimeout(8000);   // handshake TLS + API "acordando" na nuvem; se passar disso, desiste e tenta no proximo ciclo
  bool iniciou = usaHttps ? http.begin(clienteSeguro, SECRET_API_URL) : http.begin(clientePlano, SECRET_API_URL);
  if (!iniciou) {
    Serial.println("[API] URL invalida.");
    return false;
  }
  http.addHeader("Content-Type", "application/json");
  http.addHeader("X-API-Key", SECRET_API_KEY);

  int codigo = http.POST(String(corpo));
  bool ok = (codigo == 201);
  if (ok) {
    Serial.printf("[API] OK (201) -> %s\n", corpo);
  } else if (codigo > 0) {
    Serial.printf("[API] Rejeitado (HTTP %d): %s\n", codigo, http.getString().c_str());
  } else {
    Serial.printf("[API] Falha de comunicacao: %s\n", HTTPClient::errorToString(codigo).c_str());
  }
  http.end();
  return ok;
}

// Envio secundario: ThingSpeak via MQTT (uma tentativa, sem travar). Retorna true se publicou.
bool enviarParaThingSpeak(float temperatura, float umidade) {
  if (!mqtt.connected()) {
    if (!mqtt.connect(SECRET_MQTT_CLIENT_ID, SECRET_MQTT_USERNAME, SECRET_MQTT_PASSWORD)) {
      Serial.printf("[ThingSpeak] Falha ao conectar (estado %d). Ignorando por enquanto.\n", mqtt.state());
      return false;
    }
  }
  char payload[100];
  snprintf(payload, sizeof(payload), "field1=%.2f&field2=%.2f", temperatura, umidade);
  String topico = "channels/" + String((unsigned long)SECRET_CHANNEL_ID) + "/publish";
  bool ok = mqtt.publish(topico.c_str(), payload);
  Serial.printf("[ThingSpeak] %s -> %s\n", ok ? "Publicado" : "Falha ao publicar", payload);
  mqtt.loop();
  return ok;
}

void setup() {
  Serial.begin(115200);
  delay(500);
  Serial.println("\n=== Safra ESP32 ===");
  Serial.printf("Dispositivo: %s | API a cada %lu s | ThingSpeak a cada %lu s\n",
                SECRET_DEVICE_ID, INTERVALO_API_MS / 1000UL, INTERVALO_THINGSPEAK_MS / 1000UL);

  dht.begin();
  WiFi.setAutoReconnect(true);
  mqtt.setServer(mqttServer, mqttPort);
  mqtt.setSocketTimeout(2);   // se o ThingSpeak nao responder, nao segura o envio da API por muito tempo
  conectarWiFi();

  ultimaColeta = millis() - INTERVALO_API_MS;   // primeira coleta logo ao ligar
}

void loop() {
  if (millis() - ultimaColeta < INTERVALO_API_MS) {
    if (mqtt.connected()) mqtt.loop();   // mantem a conexao MQTT viva entre as publicacoes
    delay(100);
    return;
  }
  ultimaColeta = millis();

  float temperatura, umidade;
  bool enviouApi = false;

  if (!lerSensor(temperatura, umidade)) {
    Serial.println("[DHT] Sensor sem resposta. Verifique fiacao/pino. Proximo ciclo.");
  } else {
    Serial.printf("[DHT] Temperatura: %.1f C | Umidade: %.1f %%\n", temperatura, umidade);
    if (conectarWiFi()) {
      // 1) API primeiro e sempre: e ela que deixa o site em tempo real
      enviouApi = enviarParaApi(temperatura, umidade);

      // 2) ThingSpeak so no ritmo dele (20 s); se falhar, espera 60 s para nao atrasar a API
      if (millis() - ultimoThingSpeak >= esperaThingSpeakMs) {
        ultimoThingSpeak = millis();
        bool okTS = enviarParaThingSpeak(temperatura, umidade);
        esperaThingSpeakMs = okTS ? INTERVALO_THINGSPEAK_MS : ESPERA_THINGSPEAK_FALHA;
      }
    }
  }

  ciclosComFalha = enviouApi ? 0 : ciclosComFalha + 1;
  if (ciclosComFalha >= MAX_CICLOS_COM_FALHA) {
    Serial.println("[SISTEMA] Muitas falhas seguidas. Reiniciando o ESP32...");
    delay(500);
    ESP.restart();
  }
}
