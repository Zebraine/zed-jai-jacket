use std::collections::HashMap;
use std::path::Path;
use zed::{LanguageServerId, Worktree};
use zed_extension_api::{self as zed, Result, serde_json, settings::LspSettings};

struct JaiExtension {
    cached_binary_paths: HashMap<(u64, String), String>,
}

impl JaiExtension {
    fn language_server_binary_path(&mut self, server: &str, worktree: &Worktree) -> Result<String> {
        let key = (worktree.id(), server.to_owned());
        if let Some(path) = worktree.which(server) {
            self.cached_binary_paths.insert(key, path.clone());
            return Ok(path);
        }

        self.cached_binary_paths
            .get(&key)
            .filter(|path| Path::new(path).is_file())
            .cloned()
            .ok_or_else(|| {
                format!(
                    "Could not find {server} on PATH. Set lsp.{server}.binary.path in Zed settings."
                )
            })
    }
}

impl zed::Extension for JaiExtension {
    fn new() -> Self {
        Self {
            cached_binary_paths: HashMap::new(),
        }
    }

    fn language_server_command(
        &mut self,
        language_server_id: &LanguageServerId,
        worktree: &Worktree,
    ) -> Result<zed::Command> {
        let server = language_server_id.as_ref();
        let binary = LspSettings::for_worktree(server, worktree)
            .ok()
            .and_then(|settings| settings.binary);
        let (path, arguments) = binary
            .map(|binary| (binary.path, binary.arguments))
            .unwrap_or_default();
        let command = match path {
            Some(path) => path,
            None => self.language_server_binary_path(server, worktree)?,
        };
        Ok(zed::Command {
            command,
            // Both servers use stdio when launched without arguments.
            args: arguments.unwrap_or_default(),
            env: Default::default(),
        })
    }

    fn language_server_workspace_configuration(
        &mut self,
        language_server_id: &LanguageServerId,
        worktree: &Worktree,
    ) -> Result<Option<serde_json::Value>> {
        let settings = LspSettings::for_worktree(language_server_id.as_ref(), worktree)
            .ok()
            .and_then(|lsp_settings| lsp_settings.settings.clone())
            .unwrap_or_default();
        Ok(Some(settings))
    }
}

zed::register_extension!(JaiExtension);
