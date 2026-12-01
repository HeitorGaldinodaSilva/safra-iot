targetScope = 'resourceGroup'

@description('Prefixo dos recursos')
param prefix string = 'safra'

@description('Região dos App Services (precisa ser permitida pela Azure Policy da assinatura)')
param location string = resourceGroup().location

@description('SKU do App Service Plan')
param appServiceSku string = 'B1'

// ---------- Banco (MySQL gerenciado no Railway; host/porta PÚBLICOS) ----------
@secure()
param dbHost string
param dbPort string = '3306'
param dbName string
param dbUser string
@secure()
param dbPassword string

// ---------- Integrações e regras de negócio ----------
param thingspeakChannelId string
@secure()
param thingspeakReadKey string
param thingspeakFieldTemp string = 'field1'
param thingspeakFieldUmid string = 'field2'
param openMeteoLat string
param openMeteoLon string
param produtoPadrao string
param pamMunicipios string
param comexUfs string
@secure()
param codigoMissao string
@secure()
param totpChave string
@secure()
param esp32ApiKey string
param leiturasOfflineSeg string = '10'
param leiturasGetPublico string = 'false'

var suffix = uniqueString(resourceGroup().id)
var nodeAppName = '${prefix}-node-${suffix}'
var apiAppName = '${prefix}-api-${suffix}'

// ---------- Monitoramento ----------
resource logs 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: '${prefix}-logs-${suffix}'
  location: location
  properties: {
    sku: { name: 'PerGB2018' }
    retentionInDays: 30
  }
}

resource insights 'Microsoft.Insights/components@2020-02-02' = {
  name: '${prefix}-insights-${suffix}'
  location: location
  kind: 'web'
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: logs.id
  }
}

// ---------- App Service Plan (Linux) ----------
resource plan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: '${prefix}-plan-${suffix}'
  location: location
  kind: 'linux'
  sku: { name: appServiceSku }
  properties: { reserved: true }
}

// Variáveis de ambiente de PRODUÇÃO (a mesma lista vai para os dois apps)
var commonSettings = [
  { name: 'APP_ENV', value: 'production' }
  { name: 'CORS_ORIGINS', value: 'https://${nodeAppName}.azurewebsites.net' }
  { name: 'APPLICATIONINSIGHTS_CONNECTION_STRING', value: insights.properties.ConnectionString }
  // banco
  { name: 'DB_HOST', value: dbHost }
  { name: 'DB_PORT', value: dbPort }
  { name: 'DB_NAME', value: dbName }
  { name: 'DB_USER', value: dbUser }
  { name: 'DB_PASSWORD', value: dbPassword }
  // integrações
  { name: 'THINGSPEAK_CHANNEL_ID', value: thingspeakChannelId }
  { name: 'THINGSPEAK_READ_KEY', value: thingspeakReadKey }
  { name: 'THINGSPEAK_FIELD_TEMP', value: thingspeakFieldTemp }
  { name: 'THINGSPEAK_FIELD_UMID', value: thingspeakFieldUmid }
  { name: 'OPEN_METEO_LAT', value: openMeteoLat }
  { name: 'OPEN_METEO_LON', value: openMeteoLon }
  // regras de negócio e segurança
  { name: 'PRODUTO_PADRAO', value: produtoPadrao }
  { name: 'PAM_MUNICIPIOS', value: pamMunicipios }
  { name: 'COMEX_UFS', value: comexUfs }
  { name: 'CODIGO_MISSAO', value: codigoMissao }
  { name: 'TOTP_CHAVE', value: totpChave }
  { name: 'ESP32_API_KEY', value: esp32ApiKey }
  { name: 'LEITURAS_OFFLINE_SEG', value: leiturasOfflineSeg }
  { name: 'LEITURAS_GET_PUBLICO', value: leiturasGetPublico }
]

// ---------- API Node + frontend ----------
resource nodeApp 'Microsoft.Web/sites@2023-12-01' = {
  name: nodeAppName
  location: location
  kind: 'app,linux'
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'NODE|22-lts'
      appCommandLine: 'node index.js'
      alwaysOn: true
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      healthCheckPath: '/saude'
      appSettings: commonSettings
    }
  }
}

// ---------- API FastAPI ----------
resource apiApp 'Microsoft.Web/sites@2023-12-01' = {
  name: apiAppName
  location: location
  kind: 'app,linux'
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'PYTHON|3.12'
      appCommandLine: 'uvicorn app.main:app --host 0.0.0.0 --port 8000'
      alwaysOn: true
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      healthCheckPath: '/saude'
      appSettings: concat(commonSettings, [
        { name: 'WEBSITES_PORT', value: '8000' }
        { name: 'SCM_DO_BUILD_DURING_DEPLOYMENT', value: 'true' }
      ])
    }
  }
}

output nodeAppName string = nodeApp.name
output nodeUrl string = 'https://${nodeApp.properties.defaultHostName}'
output apiAppName string = apiApp.name
output apiUrl string = 'https://${apiApp.properties.defaultHostName}'
