# GitHub and Nexus upload guide

Repository and wiki URLs are filled for N0M4Dcode/N0M4Ds-CMS-Mod-Manager. The Nexus listing URL is not yet known. Publishing scripts do not automatically publish a release. Review the current verification record before uploading packages.

## URL placeholders

Edit `publishing/URLS.json` with full URLs. Run `tools/Fill-Publishing-Links.ps1` to produce ready-to-paste copies in `publishing/filled`. Templates remain unchanged. Do not publish unresolved `__...__` tokens.

## GitHub repository

1. Use the existing repository: https://github.com/N0M4Dcode/N0M4Ds-CMS-Mod-Manager. Description: **Steam-folder mod manager and custom cable/rack lighting for Cable Management Simulator.**
2. Upload the contents of the repository archive, including README.md, LICENSE.txt, package, examples, tests, tools, wiki and publishing. Do not upload the private development workspace or any locally patched PCK.
3. Use **All rights reserved** as provided; do not select an open-source licence template.
4. Create a prerelease tag `v0.3.1-alpha`. Paste the filled GitHub-Release.md. Attach the Steam installer ZIP and SHA256SUMS.txt. Optionally attach the wiki ZIP; source is already available from the repository.
5. Mark it **pre-release**. Review TESTING.md, particularly the outstanding live Steam service checks, before deciding whether to open a public alpha.

Suggested topics: `cable-management-simulator`, `godot`, `mod-manager`, `modding`, `gdscript`.

## GitHub wiki

The wiki is a separate Git repository. Enable it in repository settings, create its first page in GitHub's Wiki tab, then clone the URL GitHub displays, usually:

```text
https://github.com/YOUR-USERNAME/YOUR-REPOSITORY.wiki.git
```

Copy the contents of this kit's `wiki` folder into that checkout, including Home.md, _Sidebar.md and _Footer.md. Commit and push to the wiki's default branch. Use the existing Markdown filenames; their names determine wiki page titles and navigation links. Review the rendered installation page, tables, code blocks and sidebar after upload.

Alternatively create each page in the web editor and paste its Markdown. Putting `wiki/` in the main repository alone does not populate GitHub's Wiki tab. See [GitHub's official wiki instructions](https://docs.github.com/en/communities/documenting-your-project-with-wikis/adding-or-editing-wiki-pages).

## Nexus Mods

1. Create the listing under the appropriate Cable Management Simulator game page if available. Verify the actual game/category before publishing.
2. Use Nexus-Fields.txt for title, short description, requirements, file description and permissions.
3. Paste the **filled Nexus-Description.bbcode** into the BBCode/source editor. Preview headings, lists and links; do not paste GitHub Markdown into the BBCode field.
4. Upload the **Steam installer ZIP** as the main file. Use Manual download, not a claim of Vortex support. Do not upload the GitHub source kit as the recommended player installer.
5. Add release screenshots after checking they accurately show this version. Do not imply current game assets are included in the ZIP.
6. Match permissions to LICENSE.txt. Link the wiki and GitHub page. Fill the newly assigned Nexus URL in URLS.json if you want to cross-link it later.

## Before pressing Publish

- Confirm the download is the current ZIP and its SHA-256 matches.
- Verify no game PCK, executable, DLL, recovered script/project, save or private log is in the archive.
- Check installation/uninstall in a supported clean copy and review outstanding Steam Play/Cloud/achievement checks.
- Remove unresolved URL tokens from the text you upload.
- Preview formatting on both sites. Keep exact-build compatibility and alpha limitations visible.
- Rebuild checksums if changing any packaged file.
