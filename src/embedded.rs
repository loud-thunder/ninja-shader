use include_dir::{include_dir, Dir};
use std::path::PathBuf;
use crate::manifest::ShaderManifest;
use crate::pipeline_config::PipelineConfig;

pub static EMBEDDED_SHADERS: Dir = include_dir!("$CARGO_MANIFEST_DIR/shaders");
pub static EMBEDDED_PIPELINES: Dir = include_dir!("$CARGO_MANIFEST_DIR/pipelines");
pub static EMBEDDED_ASSETS: Dir = include_dir!("$CARGO_MANIFEST_DIR/assets");

/// Retrieve an embedded shader manifest and its paired shader source.
pub fn get_embedded_shader_manifest(name: &str) -> Option<ShaderManifest> {
    let clean = name
        .trim_start_matches("embedded://")
        .trim_start_matches("shaders/")
        .trim_start_matches("./shaders/")
        .trim_end_matches(".toml");

    // 1. Try clean.toml, or clean/manifest.toml, or clean directly
    let toml_file = EMBEDDED_SHADERS.get_file(format!("{}.toml", clean))
        .or_else(|| EMBEDDED_SHADERS.get_file(format!("{}/manifest.toml", clean)))
        .or_else(|| EMBEDDED_SHADERS.get_file(name));

    let file = toml_file?;
    let toml_str = file.contents_utf8()?;

    // Determine virtual path and relative folder
    let rel_path = file.path();
    let parent = rel_path.parent();

    // Parse manifest TOML to find the source filename
    let parsed: toml::Value = toml::from_str(toml_str).ok()?;
    let source_rel = parsed.get("source")?.as_str()?;

    let source_path = if let Some(p) = parent {
        if p.as_os_str().is_empty() {
            source_rel.to_string()
        } else {
            format!("{}/{}", p.to_string_lossy(), source_rel)
        }
    } else {
        source_rel.to_string()
    };

    let source_file = EMBEDDED_SHADERS.get_file(&source_path)
        .or_else(|| EMBEDDED_SHADERS.get_file(source_rel))?;
    let source_code = source_file.contents_utf8()?.to_string();

    ShaderManifest::load_from_str(
        toml_str,
        PathBuf::from(format!("embedded://shaders/{}", rel_path.to_string_lossy())),
        Some(source_code),
    ).ok()
}

/// List all embedded shaders sorted by name.
pub fn list_embedded_shaders() -> Vec<ShaderManifest> {
    let mut manifests = Vec::new();
    for entry in EMBEDDED_SHADERS.files() {
        if entry.path().extension().map_or(false, |ext| ext == "toml") {
            let stem = entry.path().file_stem().unwrap_or_default().to_string_lossy();
            if let Some(m) = get_embedded_shader_manifest(&stem) {
                manifests.push(m);
            }
        }
    }
    manifests.sort_by(|a, b| a.name.cmp(&b.name));
    manifests
}

/// Retrieve an embedded pipeline configuration by name, filename, or path.
pub fn get_embedded_pipeline(name_or_path: &str) -> Option<PipelineConfig> {
    let clean = name_or_path
        .trim_start_matches("embedded://")
        .trim_start_matches("pipelines/")
        .trim_start_matches("./pipelines/")
        .trim_end_matches(".toml");

    let direct_file = EMBEDDED_PIPELINES.get_file(format!("{}.toml", clean))
        .or_else(|| EMBEDDED_PIPELINES.get_file(name_or_path))
        .or_else(|| EMBEDDED_PIPELINES.get_file(format!("{}.toml", name_or_path)));

    if let Some(file) = direct_file {
        if let Some(content) = file.contents_utf8() {
            let virtual_path = PathBuf::from(format!("embedded://pipelines/{}", file.path().to_string_lossy()));
            if let Ok(cfg) = PipelineConfig::load_from_str(content, virtual_path) {
                return Some(cfg);
            }
        }
    }

    // Try finding by config name or filename
    for file in EMBEDDED_PIPELINES.files() {
        if file.path().extension().map_or(false, |ext| ext == "toml") {
            let stem = file.path().file_stem().unwrap_or_default().to_string_lossy();
            if stem == clean {
                if let Some(content) = file.contents_utf8() {
                    let virtual_path = PathBuf::from(format!("embedded://pipelines/{}", file.path().to_string_lossy()));
                    if let Ok(cfg) = PipelineConfig::load_from_str(content, virtual_path) {
                        return Some(cfg);
                    }
                }
            }
        }
    }

    None
}

/// List all embedded pipelines sorted by name.
pub fn list_embedded_pipelines() -> Vec<PipelineConfig> {
    let mut pipelines = Vec::new();
    for file in EMBEDDED_PIPELINES.files() {
        if file.path().extension().map_or(false, |ext| ext == "toml") {
            if let Some(content) = file.contents_utf8() {
                let virtual_path = PathBuf::from(format!("embedded://pipelines/{}", file.path().to_string_lossy()));
                if let Ok(cfg) = PipelineConfig::load_from_str(content, virtual_path) {
                    pipelines.push(cfg);
                }
            }
        }
    }
    pipelines.sort_by(|a, b| a.name.to_lowercase().cmp(&b.name.to_lowercase()));
    pipelines
}

/// Retrieve an embedded asset byte slice (e.g. pattern.png).
pub fn get_embedded_asset(path: &str) -> Option<&'static [u8]> {
    let clean = path
        .trim_start_matches("./")
        .trim_start_matches("assets/");

    EMBEDDED_ASSETS.get_file(clean)
        .or_else(|| EMBEDDED_ASSETS.get_file(path))
        .map(|f| f.contents())
}
