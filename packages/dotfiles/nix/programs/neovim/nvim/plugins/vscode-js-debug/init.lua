local vscodeJsDebug = {}

function vscodeJsDebug.config()
	return {
		"microsoft/vscode-js-debug",
		branch = "main",
		commit = "95ee988431ff8ce560bc439cf83119bd8b70ad8c",
		build = "npm install --legacy-peer-deps && npm run compile",
	}
end

return vscodeJsDebug
