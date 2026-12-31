const { Plugin, PluginSettingTab, Setting, debounce } = require("obsidian");

// % see-through for the whole window, including text.
// Obsidian's window isn't created as transparent, so the background can't be
// made clear on its own; fading the window is what macOS allows.
const DEFAULTS = { windowTransparency: 15 };
const MAX = 70; // capped so the window can't become invisible

module.exports = class TransparentUIPlugin extends Plugin {
  async onload() {
    this.settings = Object.assign({}, DEFAULTS, await this.loadData());
    this.save = debounce(() => this.saveData(this.settings), 300, true);
    this.addSettingTab(new TransparentUISettingTab(this.app, this));
    this.apply();
  }

  onunload() {
    window.electronWindow.setOpacity(1);
  }

  apply() {
    const percent = Math.min(this.settings.windowTransparency, MAX);
    window.electronWindow.setOpacity(1 - percent / 100);
  }
};

class TransparentUISettingTab extends PluginSettingTab {
  constructor(app, plugin) {
    super(app, plugin);
    this.plugin = plugin;
  }

  display() {
    this.containerEl.empty();
    const { settings } = this.plugin;
    const label = () => `Window transparency: ${settings.windowTransparency}%`;
    const setting = new Setting(this.containerEl)
      .setName(label())
      .setDesc("Shows what's behind the main window. Text fades too. 0% is solid.");
    setting.addSlider((slider) => {
      slider.setLimits(0, MAX, 1).setValue(settings.windowTransparency);
      // "input" fires while dragging, so the window updates live.
      slider.sliderEl.addEventListener("input", () => {
        settings.windowTransparency = Number(slider.sliderEl.value);
        setting.setName(label());
        this.plugin.apply();
        this.plugin.save();
      });
    });
  }
}
