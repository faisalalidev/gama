import { defineConfig } from '@adonisjs/bodyparser'

const bodyParserConfig = defineConfig({
  whitelistedMethods: ['POST', 'PUT', 'PATCH', 'DELETE'],
  json: {
    limit: '1mb',
    strict: true,
    types: [
      'application/json',
      'application/json-patch+json',
      'application/vnd.api+json',
      'application/csp-report',
    ],
  },
  form: {
    limit: '1mb',
    queryString: {},
    types: ['application/x-www-form-urlencoded'],
  },
  raw: {
    limit: '1mb',
    queryString: {},
    types: ['text/*'],
  },
  multipart: {
    limit: '20mb',
    processManually: [],
    autoProcess: true,
    convertEmptyStringsToNull: true,
    types: ['multipart/form-data'],
  },
})

export default bodyParserConfig
