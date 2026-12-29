# Lilac Graphite

A standalone dark theme for this Forgejo 16 service. The stylesheet imports the instance’s own Forgejo Dark over a relative URL. It has no build step or external dependencies.

[Repository](lilac-graphite-previews/repository.png) · [Mobile](lilac-graphite-previews/repository-mobile.png) · [Issues](lilac-graphite-previews/issues.png) · [Pull requests on mobile](lilac-graphite-previews/pulls-mobile.png) · [Source code](lilac-graphite-previews/source.png) · [Organization](lilac-graphite-previews/organization.png) · [User profile](lilac-graphite-previews/profile.png) · [Settings](lilac-graphite-previews/settings.png)

The previews use sample markup and the stylesheets from Forgejo 16.0.5.

## Install or update

From the theme repository on the Podman host, run the following command as the user who owns the container. It restarts only `forgejo`, so expect a short interruption.

```sh
./install-lilac-graphite.sh
```

The installer copies the CSS into `/data/gitea/public/assets/css/theme-lilac-graphite.css` and registers `lilac-graphite` in the `[ui]` section of `/data/gitea/conf/app.ini`. Both files live on the existing `forgejo_data` volume. The installer saves a private backup beside the configuration before changing it, keeps the site default and existing choices, then checks the CSS served on port 5000 against the local file.

Choose **Settings → Appearance → Theme → lilac-graphite** and save. Hard-refresh after a CSS update if the browser has cached the old version.

## Customize

Edit `theme-lilac-graphite.css` here and rerun the installer. The first block contains the palette, panel and control radii, page width, padding, fonts, blur and shadows. The native Forgejo variables below it control the components. The final sections cover layout and component-specific rules.

Repository, organization and user actions share `--lg-action-height` and `--lg-action-font`. The default minimum height is 36px. The coarse-pointer media query raises it to 40px for touch controls.

Use `--lg-badge-height` and `--lg-badge-font` to resize visibility badges, tab counts and issue labels together. Issue labels retain their project colors. Adjust `--lg-issue-inset` to change the horizontal padding of the issue and pull request rows and their toolbar.

### Syntax highlighting

The `--tn-*` variables adapt [Enkia’s Tokyo Night VS Code palette](https://github.com/tokyo-night/tokyo-night-vscode-theme/blob/master/themes/tokyo-night-color-theme.json) to Forgejo’s Chroma tokens in source views, Markdown code blocks and diffs. Comments are a little brighter for readability. Forgejo still controls added and removed line backgrounds.

The theme also styles the classic CodeMirror editor. Forgejo 16 generates the live CodeMirror 6 editor’s token classes at runtime, so the stylesheet adjusts its canvas, active line and selection while retaining its built-in token colors.

### Upgrades

When upgrading Forgejo, check the Dark import, menus, editor and diffs. The first install records the available themes in `THEMES`. Add any newly shipped themes you want to expose after an upgrade to that list.

## Remove

Switch users of the theme to a built-in theme. Remove only `lilac-graphite` from the `[ui]` theme list, delete the custom stylesheet from the volume and restart `forgejo`. If this was the only theme customization, removing the entire `THEMES` setting restores automatic use of the built-in list.
