# Publishing Guide for i18n-view.nvim

Your plugin is ready to be published! Follow these steps:

## ✅ What's Already Done

- [x] Plugin structure created
- [x] LICENSE file (MIT)
- [x] README.md with installation instructions
- [x] .gitignore
- [x] Vim help documentation (doc/i18n-view.txt)
- [x] Plugin initialization file
- [x] Git repository initialized
- [x] Initial commit created

## 📋 Next Steps

### 1. Create GitHub Repository

#### Option A: Using GitHub CLI (gh)
```bash
cd ~/projects/i18n-view.nvim
gh repo create i18n-view.nvim --public --source=. --remote=origin --push
```

#### Option B: Manual (via github.com)
1. Go to https://github.com/new
2. Repository name: `i18n-view.nvim`
3. Description: "Inline i18n translation preview for React in Neovim"
4. Public repository
5. Don't initialize with README (we already have one)
6. Create repository

Then connect and push:
```bash
cd ~/projects/i18n-view.nvim
git remote add origin https://github.com/YOURUSERNAME/i18n-view.nvim.git
git push -u origin main
```

### 2. Update README with Your Username

After creating the repo, update the README.md badges and installation:
```bash
# Replace 'yourusername' with your actual GitHub username
sed -i 's/yourusername/YOUR_ACTUAL_USERNAME/g' README.md
sed -i 's/yourusername/YOUR_ACTUAL_USERNAME/g' doc/i18n-view.txt
git add README.md doc/i18n-view.txt
git commit -m "Update username in documentation"
git push
```

### 3. Create a Release

```bash
# Tag version
git tag -a v1.0.0 -m "Release v1.0.0 - Initial stable release"
git push origin v1.0.0

# Or using GitHub CLI
gh release create v1.0.0 \
  --title "v1.0.0 - Initial Release" \
  --notes "Initial stable release of i18n-view.nvim

Features:
- Inline translation preview with virtual text
- Multi-line pattern support  
- High performance with JSON caching
- React i18n support (t(), i18n.t(), JSX)
- Multi-locale support
- Customizable appearance
- Comprehensive documentation"
```

### 4. Optional: Record a Demo

Create a demo GIF using one of these tools:
- [asciinema](https://asciinema.org/) - Terminal recording
- [vhs](https://github.com/charmbracelet/vhs) - Automated terminal GIFs
- [peek](https://github.com/phw/peek) - Simple screen recorder

Then add it to README.md:
```markdown
## Demo

![Demo](demo.gif)
```

### 5. Submit to Plugin Directories

#### awesome-neovim
1. Fork: https://github.com/rockerBOO/awesome-neovim
2. Add your plugin under "Internationalization" or "Editing Support"
3. Create PR

Format:
```markdown
- [yourusername/i18n-view.nvim](https://github.com/yourusername/i18n-view.nvim) - Inline translation preview for React i18n keys
```

#### neovimcraft
1. Go to https://neovimcraft.com/submit
2. Enter your repo URL
3. Submit

#### dotfyle
Automatic! Will be indexed automatically once repo is public.

### 6. Share It!

Post about your plugin:
- [r/neovim](https://reddit.com/r/neovim)
- [Neovim Discord](https://discord.gg/neovim)
- Twitter/X with #neovim hashtag

### 7. Maintain It

Set up GitHub Actions for:
- Auto-generating docs
- Running tests (if you add them)
- Linting

Example `.github/workflows/ci.yml`:
```yaml
name: CI

on: [push, pull_request]

jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: JohnnyMorganz/stylua-action@v3
        with:
          token: ${{ secrets.GITHUB_TOKEN }}
          version: latest
          args: --check .
```

## 📝 Checklist Before Publishing

- [ ] Git repository created on GitHub
- [ ] Username updated in README.md and docs
- [ ] Initial release (v1.0.0) created
- [ ] Demo GIF/screenshot added (optional)
- [ ] Submitted to awesome-neovim (optional)
- [ ] Posted on r/neovim (optional)

## 🎉 You're Done!

Users can now install your plugin with:

```lua
{
  "yourusername/i18n-view.nvim",
  config = function()
    require("i18n-view").setup()
  end
}
```

## 📚 Additional Resources

- [Neovim Plugin Guide](https://neovim.io/doc/user/usr_41.html)
- [awesome-neovim](https://github.com/rockerBOO/awesome-neovim)
- [How to Write Neovim Plugins](https://github.com/nanotee/nvim-lua-guide)

---

**Repository Location**: `/home/supun/projects/i18n-view.nvim`

Good luck! 🚀

