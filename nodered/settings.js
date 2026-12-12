/**
 * Minimal Node-RED settings for the Railway IoT stack.
 * Everything is driven by Railway variables:
 *   NODE_RED_USERNAME / NODE_RED_PASSWORD   editor login
 *   NODE_RED_CREDENTIAL_SECRET              stable key for encrypted flow credentials
 *   PORT                                    HTTP port (Railway)
 *   MQTT_HOST / MQTT_PORT / MQTT_USER / MQTT_PASS, INFLUXDB_URL / INFLUXDB_TOKEN ...
 *                                           available to flows as ${ENV_VAR}
 */
var bcrypt = require("bcryptjs")

// Liveness endpoint for Railway (runs before adminAuth, no credentials needed).
function healthz(req, res, next) {
    if (req.method === "GET" && req.path === "/healthz") {
        res.status(200).json({status: "ok"})
        return
    }
    next()
}

var username = process.env.NODE_RED_USERNAME
var passwordHash = bcrypt.hashSync(process.env.NODE_RED_PASSWORD || "", 8)

module.exports = {
    flowFile: "flows.json",
    credentialSecret: process.env.NODE_RED_CREDENTIAL_SECRET,
    flowFilePretty: true,

    adminAuth: {
        type: "credentials",
        users: [{username: username, password: passwordHash, permissions: "*"}]
    },

    uiPort: process.env.PORT || 1880,
    uiHost: "::",
    httpAdminMiddleware: healthz,
    httpNodeMiddleware: healthz,

    diagnostics: {enabled: true, ui: true},
    runtimeState: {enabled: false, ui: false},
    logging: {console: {level: "info", metrics: false, audit: false}},
    exportGlobalContextKeys: false,
    contextStorage: {default: {module: "localfilesystem"}},
    editorTheme: {
        projects: {enabled: false}
    },
    externalModules: {
        palette: {allowInstall: true}
    },
    functionExternalModules: true,
    functionTimeout: 0,
    debugMaxLength: 1000
}
