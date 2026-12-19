local vscodeJsDebug = {}

function vscodeJsDebug.config()
	return {
		"microsoft/vscode-js-debug",
		branch = "main",
		commit = "e52b3a9f4dc437a2d0bbe01dddbd885c92a84ce3",
		build = "npm install --legacy-peer-deps && npm run compile",
	}
end

return vscodeJsDebug
