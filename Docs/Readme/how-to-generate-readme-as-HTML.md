# .md and .html files
Please translate .md files (not HTML), it's convenient for everyone including yourself.

# Instructions
1. Go to https://github.com/jgm/pandoc/releases/ 
2. Download windows .zip version
3. Change path to where you extracted pandoc, and run the commands:

```
cd kam_remake_git\Docs\Readme
pandoc.exe -c readme.css -s -f gfm getting-started_eng.md -o Readme_eng.html --metadata-file=".\Readme\metadata_eng.yml --embed-resources
pandoc.exe -c readme.css -s -f gfm getting-started_ger.md -o Readme_ger.html --metadata-file=".\Readme\metadata_ger.yml --embed-resources
pandoc.exe -c readme.css -s -f gfm getting-started_pol.md -o Readme_pol.html --metadata-file=".\Readme\metadata_pol.yml --embed-resources
pandoc.exe -c readme.css -s -f gfm getting-started_rus.md -o Readme_rus.html --metadata-file=".\Readme\metadata_rus.yml --embed-resources
```

# How to fix broken links in top bar
- links must be lowercase and with spaces replaced with hyphens (-)
- emojis must be replaced with their names in section name (for HTML compatibility) and in the link itself

Example: if your section is called "🌳 System requirements", then
- the internal link will be `[System requirements](#deciduous_tree-system-requirements)`
- the section name will look like `## :deciduous_tree: System requirements`

You can check emoji names ie. here: https://www.w3schools.com/charsets/ref_emoji_intro.asp
