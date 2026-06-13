import { preferences } from '@kit.ArkData'
import { Constants } from '../common/Constants'

export class PreferencesHelper {
  private static instance: PreferencesHelper
  private pref: preferences.Preferences | null = null

  static getInstance(): PreferencesHelper {
    if (!PreferencesHelper.instance) {
      PreferencesHelper.instance = new PreferencesHelper()
    }
    return PreferencesHelper.instance
  }

  async init(context: Context): Promise<void> {
    this.pref = await preferences.getPreferences(context, Constants.PREF_NAME)
  }

  async isLoggedIn(): Promise<boolean> {
    if (!this.pref) return false
    return (await this.pref.get(Constants.KEY_IS_LOGGED_IN, false)) as boolean
  }

  async setLoggedIn(loggedIn: boolean): Promise<void> {
    if (!this.pref) return
    await this.pref.put(Constants.KEY_IS_LOGGED_IN, loggedIn)
    await this.pref.flush()
  }

  async getUserId(): Promise<string> {
    if (!this.pref) return ''
    return (await this.pref.get(Constants.KEY_USER_ID, '')) as string
  }

  async setUserId(userId: string): Promise<void> {
    if (!this.pref) return
    await this.pref.put(Constants.KEY_USER_ID, userId)
    await this.pref.flush()
  }

  async getUserName(): Promise<string> {
    if (!this.pref) return ''
    return (await this.pref.get(Constants.KEY_USER_NAME, '')) as string
  }

  async setUserName(userName: string): Promise<void> {
    if (!this.pref) return
    await this.pref.put(Constants.KEY_USER_NAME, userName)
    await this.pref.flush()
  }

  async isRememberPassword(): Promise<boolean> {
    if (!this.pref) return false
    return (await this.pref.get(Constants.KEY_REMEMBER_PASSWORD, false)) as boolean
  }

  async setRememberPassword(remember: boolean): Promise<void> {
    if (!this.pref) return
    await this.pref.put(Constants.KEY_REMEMBER_PASSWORD, remember)
    await this.pref.flush()
  }

  async getSavedAccount(): Promise<string> {
    if (!this.pref) return ''
    return (await this.pref.get(Constants.KEY_SAVED_ACCOUNT, '')) as string
  }

  async setSavedAccount(account: string): Promise<void> {
    if (!this.pref) return
    await this.pref.put(Constants.KEY_SAVED_ACCOUNT, account)
    await this.pref.flush()
  }

  async getSavedPassword(): Promise<string> {
    if (!this.pref) return ''
    return (await this.pref.get(Constants.KEY_SAVED_PASSWORD, '')) as string
  }

  async setSavedPassword(password: string): Promise<void> {
    if (!this.pref) return
    await this.pref.put(Constants.KEY_SAVED_PASSWORD, password)
    await this.pref.flush()
  }

  async clearLoginState(): Promise<void> {
    if (!this.pref) return
    await this.pref.put(Constants.KEY_IS_LOGGED_IN, false)
    await this.pref.put(Constants.KEY_USER_ID, '')
    await this.pref.put(Constants.KEY_USER_NAME, '')
    await this.pref.flush()
  }

  async saveLoginInfo(userId: string, userName: string): Promise<void> {
    if (!this.pref) return
    await this.pref.put(Constants.KEY_IS_LOGGED_IN, true)
    await this.pref.put(Constants.KEY_USER_ID, userId)
    await this.pref.put(Constants.KEY_USER_NAME, userName)
    await this.pref.flush()
  }

  async isDarkMode(): Promise<boolean> {
    if (!this.pref) return false
    return (await this.pref.get('is_dark_mode', false)) as boolean
  }

  async setDarkMode(darkMode: boolean): Promise<void> {
    if (!this.pref) return
    await this.pref.put('is_dark_mode', darkMode)
    await this.pref.flush()
  }
}
