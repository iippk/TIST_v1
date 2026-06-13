import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { relationalStore } from '@kit.ArkData';
import { RdbHelper } from '../utils/RdbHelper';
import { PreferencesHelper } from '../utils/PreferencesHelper';
import { LocationUtil } from '../utils/LocationUtil';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  async onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): Promise<void> {
    // 将UIAbilityContext存储到AppStorage，供全局使用（定位、导航等需要真正的AbilityContext）
    AppStorage.setOrCreate('abilityContext', this.context)
    // 同时存储到LocationUtil的静态变量（比AppStorage更可靠）
    LocationUtil.setAbilityContext(this.context)

    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }

    try {
      await relationalStore.deleteRdbStore(this.context, 'shantou_travel.db');
      hilog.info(DOMAIN, 'testTag', 'Old database cleaned');
    } catch (err) {
      hilog.info(DOMAIN, 'testTag', 'No old database to clean');
    }

    try {
      await RdbHelper.getInstance().init(this.context);
      hilog.info(DOMAIN, 'testTag', 'RDB init success');
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'RDB init failed: %{public}s', JSON.stringify(err));
    }

    try {
      await PreferencesHelper.getInstance().init(this.context);
      const darkMode = await PreferencesHelper.getInstance().isDarkMode()
      AppStorage.setOrCreate('isDarkMode', darkMode)
      hilog.info(DOMAIN, 'testTag', 'Preferences init success, darkMode: %{public}s', darkMode.toString());
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Preferences init failed: %{public}s', JSON.stringify(err));
    }

    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    windowStage.getMainWindow().then((win: window.Window) => {
      win.setWindowLayoutFullScreen(true)
      const sysBarProps: window.SystemBarProperties = {
        statusBarColor: '#00000000',
        statusBarContentColor: '#FFFFFF',
        navigationBarColor: '#00000000',
        navigationBarContentColor: '#FFFFFF'
      }
      win.setWindowSystemBarProperties(sysBarProps)
    }).catch((err: Error) => {
      hilog.error(DOMAIN, 'testTag', 'Failed to set full screen. Cause: %{public}s', JSON.stringify(err));
    })

    windowStage.loadContent('pages/SplashPage', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}
