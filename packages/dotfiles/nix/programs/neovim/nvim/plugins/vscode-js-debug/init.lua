local vscodeJsDebug = {}

function vscodeJsDebug.config()
	return {
		"microsoft/vscode-js-debug",
		branch = "main",
		commit = "c4ff2f3cd54d2fe6c0a45f46e01d2e58291b9243",
		build = "npm install --legacy-peer-deps && npm run compile",
	}
end

return vscodeJsDebug
