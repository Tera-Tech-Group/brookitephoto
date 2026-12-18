//! Norite and BrookitePhoto links (Help menu, About dialog).

/// The app's slug on norite.studio.
pub const APP: &str = "brookitephoto";
/// The Norite Suite.
pub const WEBSITE: &str = "https://norite.studio";
/// This app's page.
pub const APP_PAGE: &str = "https://norite.studio/brookitephoto";
/// This app's documentation.
pub const DOCS: &str = "https://norite.studio/docs/brookitephoto";
/// This app's source repository.
pub const GITHUB: &str = "https://github.com/Tera-Tech-Group/brookitephoto";

/// Where BrookitePhoto releases are published. Startup and manual checks point here,
/// not at the upstream project.
pub const RELEASES_PAGE: &str = "https://norite.studio/brookitephoto";

/// (UI command id, menu label, URL) for each link, in Help-menu order.
pub const HELP: &str = DOCS;

pub const LINKS: &[(&str, &str, &str)] = &[
    ("app.help", "BrookitePhoto Help", HELP),
    ("app.website", "BrookitePhoto", APP_PAGE),
    ("app.github", "BrookitePhoto on GitHub", GITHUB),
    ("app.norite", "Norite Suite", WEBSITE),
    ("app.feedback", "Send Feedback…", FEEDBACK),
];

/// Where feedback and bug reports go.
pub const FEEDBACK: &str = "https://github.com/Tera-Tech-Group/brookitephoto/issues/new";

/// The URL behind a link command id.
pub fn url_of(cmd: &str) -> Option<&'static str> {
    LINKS.iter().find(|(id, _, _)| *id == cmd).map(|(_, _, u)| *u)
}

/// Open `url` in the user's browser (through the host's `open_url` service).
pub fn open(app: &mut crate::LightcraftApp, url: &str) -> Result<serde_json::Value, String> {
    let open = app.services.open_url.as_mut().ok_or("can't open links here")?;
    open(url)?;
    Ok(serde_json::json!({ "url": url }))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn links_are_https_and_name_this_app() {
        for (id, label, url) in LINKS {
            assert!(url.starts_with("https://"), "{id}");
            assert!(!label.is_empty());
            assert_eq!(url_of(id), Some(*url));
            assert!(!url.contains("discord"), "{id}");
            assert!(!url.contains("getartcraft"), "{id}");
            assert!(!url.contains("storytold"), "{id}");
        }
        assert!(APP_PAGE.ends_with(&format!("/{APP}")));
        assert!(DOCS.ends_with(&format!("/docs/{APP}")));
        assert_eq!(RELEASES_PAGE, APP_PAGE);
        assert!(GITHUB.contains("Tera-Tech-Group/brookitephoto"));
    }
}
