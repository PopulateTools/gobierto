// It has its own file to run before the modules that use it: all the imports of
// a file run before its code
import { I18n } from 'i18n-js'
import translations from '../../i18n/translations.json'

window.I18n = new I18n(translations)
