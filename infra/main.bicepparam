using './main.bicep'

// Sem segredos aqui: todos os valores vêm de variáveis de ambiente da sessão
// (carregadas do Backend/.env em desenvolvimento ou dos secrets em CI).
param dbHost = readEnvironmentVariable('DB_HOST')
param dbPort = readEnvironmentVariable('DB_PORT')
param dbName = readEnvironmentVariable('DB_NAME')
param dbUser = readEnvironmentVariable('DB_USER')
param dbPassword = readEnvironmentVariable('DB_PASSWORD')

param thingspeakChannelId = readEnvironmentVariable('THINGSPEAK_CHANNEL_ID')
param thingspeakReadKey = readEnvironmentVariable('THINGSPEAK_READ_KEY')
param thingspeakFieldTemp = readEnvironmentVariable('THINGSPEAK_FIELD_TEMP')
param thingspeakFieldUmid = readEnvironmentVariable('THINGSPEAK_FIELD_UMID')
param openMeteoLat = readEnvironmentVariable('OPEN_METEO_LAT')
param openMeteoLon = readEnvironmentVariable('OPEN_METEO_LON')

param produtoPadrao = readEnvironmentVariable('PRODUTO_PADRAO')
param pamMunicipios = readEnvironmentVariable('PAM_MUNICIPIOS')
param comexUfs = readEnvironmentVariable('COMEX_UFS')
param codigoMissao = readEnvironmentVariable('CODIGO_MISSAO')
param totpChave = readEnvironmentVariable('TOTP_CHAVE')
param esp32ApiKey = readEnvironmentVariable('ESP32_API_KEY')
param leiturasOfflineSeg = readEnvironmentVariable('LEITURAS_OFFLINE_SEG')
param leiturasGetPublico = readEnvironmentVariable('LEITURAS_GET_PUBLICO')
