local vscodeJsDebug = {}

function vscodeJsDebug.config()
	return {
		"microsoft/vscode-js-debug",
		branch = "main",
		commit = "9b7107e06eb71dd7d80e8df879d9bac16756cdb3",
		build = "npm install --legacy-peer-deps && npm run compile",
	}
end

return vscodeJsDebug
