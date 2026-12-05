local vscodeJsDebug = {}

function vscodeJsDebug.config()
	return {
		"microsoft/vscode-js-debug",
		branch = "main",
		commit = "b79c2a08771409e3157b505c9c64f0e5355a2bfe",
		build = "npm install --legacy-peer-deps && npm run compile",
	}
end

return vscodeJsDebug
