import Foundation
import SwiftUI

/// Supported UI languages. Chinese is the source language; the rest are
/// translations. The active language follows the system locale on first
/// launch and can be overridden in Settings.
enum XYLanguage: String, CaseIterable, Identifiable {
    case system
    case zh
    case en
    case es
    case ru
    case ja
    case fr

    var id: String { rawValue }

    /// Name shown in the language picker, always in that language.
    var nativeName: String {
        switch self {
        case .system: return "跟随系统"
        case .zh: return "简体中文"
        case .en: return "English"
        case .es: return "Español"
        case .ru: return "Русский"
        case .ja: return "日本語"
        case .fr: return "Français"
        }
    }

    /// Resolve `.system` against the device's preferred languages.
    static func resolved(_ selection: XYLanguage) -> XYLanguage {
        guard selection == .system else { return selection }
        for preferred in Locale.preferredLanguages {
            let code = preferred.split(separator: "-").first.map(String.init)?.lowercased() ?? ""
            switch code {
            case "zh": return .zh
            case "en": return .en
            case "es": return .es
            case "ru": return .ru
            case "ja": return .ja
            case "fr": return .fr
            default: continue
            }
        }
        return .en
    }
}

/// Observable language state shared across the app.
@MainActor
final class Localizer: ObservableObject {
    static let shared = Localizer()

    @AppStorage("xy.language") private var stored: String = XYLanguage.system.rawValue

    @Published private(set) var language: XYLanguage = .en

    private init() {
        language = XYLanguage.resolved(XYLanguage(rawValue: stored) ?? .system)
    }

    var selection: XYLanguage {
        get { XYLanguage(rawValue: stored) ?? .system }
        set {
            stored = newValue.rawValue
            language = XYLanguage.resolved(newValue)
        }
    }

    /// Look up a key in the active language, falling back to Chinese then the key.
    func t(_ key: String) -> String {
        if let value = Self.tables[language]?[key] { return value }
        if let value = Self.tables[.zh]?[key] { return value }
        return key
    }
}

// MARK: - String tables

extension Localizer {
    static let tables: [XYLanguage: [String: String]] = [
        .zh: zh,
        .en: en,
        .es: es,
        .ru: ru,
        .ja: ja,
        .fr: fr
    ]

    static let zh: [String: String] = [
        "player.noAudio": "该曲目暂无音频",
        "player.noAudioHint": "此曲目未托管音频文件，可在 YouTube 收听。",
        "settings.media": "媒体服务器",
        "settings.mediaSave": "保存",
        "settings.mediaSaved": "已保存",
        "settings.mediaHint": "填入你自己的媒体服务器地址后即可播放。地址仅保存在本机。",
        "auth.badPassword": "密码不正确",
        "auth.shortUsername": "用户名至少 3 个字符",
        "auth.shortPassword": "密码至少 8 个字符",
        "auth.exists": "该用户名已被注册",
        "tab.home": "首页",
        "tab.explore": "探索",
        "tab.library": "音乐库",
        "tab.search": "搜索",
        "tab.settings": "设置",

        "common.all": "全部",
        "common.collapse": "收起",
        "common.done": "完成",
        "common.cancel": "取消",
        "common.close": "关闭",
        "common.clear": "清空",
        "common.play": "播放",
        "common.pause": "暂停",
        "common.next": "下一首",
        "common.previous": "上一首",
        "common.more": "更多",
        "common.retry": "重试",
        "common.loading": "加载中…",

        "home.title": "玄音台",
        "home.recommended": "为你推荐",
        "home.quickPicks": "快速选择",

        "explore.title": "探索",
        "explore.mood.quiet": "静心",
        "explore.mood.sleep": "助眠",
        "explore.mood.focus": "专注",
        "explore.mood.tao": "道乐",
        "explore.mood.chant": "梵音",
        "explore.mood.folk": "民乐",

        "library.title": "音乐库",
        "library.playlists": "播放列表",
        "library.channels": "频道",
        "library.favorites": "我的收藏",
        "library.history": "观看历史",
        "library.notifications": "通知",
        "library.filter.playlists": "播放列表",
        "library.filter.songs": "歌曲",
        "library.filter.albums": "专辑",
        "library.filter.artists": "艺人",
        "library.filter.downloaded": "已下载",
        "library.playlistMeta": "播放列表 · %d 首",
        "library.channelMeta": "频道 · %d 个视频",

        "search.title": "搜索",
        "search.placeholder": "搜索歌曲、艺人、频道",
        "search.browse": "浏览全部",
        "search.empty": "没有找到「%@」",

        "player.nowPlaying": "正在播放",
        "player.lyrics": "歌词",
        "player.queue": "播放列表",
        "player.comments": "评论",
        "player.upNext": "下一首",
        "player.noLyrics": "暂无歌词",
        "player.noLyricsHint": "该曲目没有提供歌词文本",
        "player.tags": "标签",
        "player.openInYouTube": "在 YouTube 打开",
        "player.queueCount": "共 %d 首",
        "player.queueEmpty": "播放列表为空",
        "player.queueEmptyHint": "从首页选择一首开始播放",
        "player.clearQueue": "清空",

        "comments.title": "评论",
        "comments.empty": "还没有评论",
        "comments.emptyHint": "来说点什么吧",
        "comments.placeholder": "添加评论…",
        "comments.loginRequired": "登录后可发表评论",

        "favorites.title": "我的收藏",
        "favorites.empty": "还没有收藏",
        "favorites.emptyHint": "在播放页点 ♥ 收藏喜欢的音频",

        "history.title": "观看历史",
        "history.empty": "还没有观看记录",
        "history.emptyHint": "播放过的音频会出现在这里",
        "history.clearConfirm": "清空全部观看历史？",

        "notifications.title": "通知",
        "notifications.empty": "没有通知",
        "notifications.emptyHint": "有新消息时会显示在这里",

        "channel.subscribe": "订阅",
        "channel.subscribed": "已订阅",
        "channel.meta": "%@ · %d 个视频",

        "playlist.playAll": "播放全部",
        "playlist.meta": "%d 首 · %@",

        "account.title": "账号",
        "account.notLoggedIn": "未登录",
        "account.loginHint": "登录后可同步收藏、历史与订阅",
        "account.login": "登录 / 注册",
        "account.logout": "退出登录",
        "account.logoutConfirm": "确定退出登录？",
        "account.favorites": "收藏",
        "account.history": "历史",
        "account.notifications": "通知",

        "auth.login": "登录",
        "auth.register": "注册",
        "auth.account": "用户名或邮箱",
        "auth.email": "邮箱",
        "auth.password": "密码",
        "auth.remember": "记住我",
        "auth.loginHint": "登录以同步收藏与历史",
        "auth.registerHint": "创建账号",
        "auth.toRegister": "没有账号？注册",
        "auth.toLogin": "已有账号？登录",

        "settings.title": "设置",
        "settings.playback": "播放",
        "settings.autoplay": "自动播放下一首",
        "settings.background": "后台播放",
        "settings.sleepTimer": "定时关闭",
        "settings.repeat": "循环模式",
        "settings.shuffle": "随机播放",
        "settings.repeat.off": "关闭",
        "settings.repeat.all": "列表循环",
        "settings.repeat.one": "单曲循环",
        "settings.audio": "音频",
        "settings.highQuality": "高品质音频",
        "settings.cellular": "使用蜂窝网络播放",
        "settings.mute": "静音",
        "settings.unmute": "取消静音",
        "settings.appearance": "外观",
        "settings.showLyrics": "显示歌词入口",
        "settings.themeColor": "主题色",
        "settings.themeViolet": "紫罗兰",
        "settings.language": "语言",
        "settings.storage": "存储",
        "settings.cacheSize": "缓存占用",
        "settings.clearCache": "清除缓存",
        "settings.clearHistory": "清空观看历史",
        "settings.account": "账号",
        "settings.about": "关于",
        "settings.version": "版本",
        "settings.author": "作者",
        "settings.website": "官方网站",
        "settings.copyright": "内容版权",
        "settings.tagline": "玄音台 · 听得见的文化",
        "settings.authorLine": "作者 Leechuihui · https://github.com/Leechuihui",
        "settings.minutes": "%d 分钟",
        "settings.off": "关闭"
    ]

    static let en: [String: String] = [
        "player.noAudio": "No audio for this track",
        "player.noAudioHint": "This track has no hosted audio file. Listen on YouTube instead.",
        "settings.media": "Media server",
        "settings.mediaSave": "Save",
        "settings.mediaSaved": "Saved",
        "settings.mediaHint": "Enter your own media server base URL to enable playback. Stored on this device only.",
        "auth.badPassword": "Incorrect password",
        "auth.shortUsername": "Username must be at least 3 characters",
        "auth.shortPassword": "Password must be at least 8 characters",
        "auth.exists": "That username is already taken",
        "tab.home": "Home",
        "tab.explore": "Explore",
        "tab.library": "Library",
        "tab.search": "Search",
        "tab.settings": "Settings",

        "common.all": "All",
        "common.collapse": "Less",
        "common.done": "Done",
        "common.cancel": "Cancel",
        "common.close": "Close",
        "common.clear": "Clear",
        "common.play": "Play",
        "common.pause": "Pause",
        "common.next": "Next",
        "common.previous": "Previous",
        "common.more": "More",
        "common.retry": "Retry",
        "common.loading": "Loading…",

        "home.title": "XUANYIN",
        "home.recommended": "Made for you",
        "home.quickPicks": "Quick picks",

        "explore.title": "Explore",
        "explore.mood.quiet": "Calm",
        "explore.mood.sleep": "Sleep",
        "explore.mood.focus": "Focus",
        "explore.mood.tao": "Taoist",
        "explore.mood.chant": "Chant",
        "explore.mood.folk": "Folk",

        "library.title": "Library",
        "library.playlists": "Playlists",
        "library.channels": "Channels",
        "library.favorites": "Favorites",
        "library.history": "History",
        "library.notifications": "Notifications",
        "library.filter.playlists": "Playlists",
        "library.filter.songs": "Songs",
        "library.filter.albums": "Albums",
        "library.filter.artists": "Artists",
        "library.filter.downloaded": "Downloaded",
        "library.playlistMeta": "Playlist · %d tracks",
        "library.channelMeta": "Channel · %d videos",

        "search.title": "Search",
        "search.placeholder": "Search songs, artists, channels",
        "search.browse": "Browse all",
        "search.empty": "No results for “%@”",

        "player.nowPlaying": "Now playing",
        "player.lyrics": "Lyrics",
        "player.queue": "Queue",
        "player.comments": "Comments",
        "player.upNext": "Up next",
        "player.noLyrics": "No lyrics",
        "player.noLyricsHint": "This track has no lyric text",
        "player.tags": "Tags",
        "player.openInYouTube": "Open in YouTube",
        "player.queueCount": "%d tracks",
        "player.queueEmpty": "Queue is empty",
        "player.queueEmptyHint": "Pick a track from Home to start",
        "player.clearQueue": "Clear",

        "comments.title": "Comments",
        "comments.empty": "No comments yet",
        "comments.emptyHint": "Be the first to say something",
        "comments.placeholder": "Add a comment…",
        "comments.loginRequired": "Sign in to comment",

        "favorites.title": "Favorites",
        "favorites.empty": "No favorites yet",
        "favorites.emptyHint": "Tap ♥ on the player to save a track",

        "history.title": "History",
        "history.empty": "No history yet",
        "history.emptyHint": "Tracks you play will appear here",
        "history.clearConfirm": "Clear all watch history?",

        "notifications.title": "Notifications",
        "notifications.empty": "No notifications",
        "notifications.emptyHint": "New messages will appear here",

        "channel.subscribe": "Subscribe",
        "channel.subscribed": "Subscribed",
        "channel.meta": "%@ · %d videos",

        "playlist.playAll": "Play all",
        "playlist.meta": "%d tracks · %@",

        "account.title": "Account",
        "account.notLoggedIn": "Not signed in",
        "account.loginHint": "Sign in to sync favorites, history and subscriptions",
        "account.login": "Sign in / Sign up",
        "account.logout": "Sign out",
        "account.logoutConfirm": "Sign out of your account?",
        "account.favorites": "Favorites",
        "account.history": "History",
        "account.notifications": "Notifications",

        "auth.login": "Sign in",
        "auth.register": "Sign up",
        "auth.account": "Username or email",
        "auth.email": "Email",
        "auth.password": "Password",
        "auth.remember": "Remember me",
        "auth.loginHint": "Sign in to sync favorites and history",
        "auth.registerHint": "Create an account",
        "auth.toRegister": "No account? Sign up",
        "auth.toLogin": "Already have an account? Sign in",

        "settings.title": "Settings",
        "settings.playback": "Playback",
        "settings.autoplay": "Autoplay next",
        "settings.background": "Background audio",
        "settings.sleepTimer": "Sleep timer",
        "settings.repeat": "Repeat",
        "settings.shuffle": "Shuffle",
        "settings.repeat.off": "Off",
        "settings.repeat.all": "Repeat all",
        "settings.repeat.one": "Repeat one",
        "settings.audio": "Audio",
        "settings.highQuality": "High quality audio",
        "settings.cellular": "Stream on cellular",
        "settings.mute": "Mute",
        "settings.unmute": "Unmute",
        "settings.appearance": "Appearance",
        "settings.showLyrics": "Show lyrics entry",
        "settings.themeColor": "Theme color",
        "settings.themeViolet": "Violet",
        "settings.language": "Language",
        "settings.storage": "Storage",
        "settings.cacheSize": "Cache size",
        "settings.clearCache": "Clear cache",
        "settings.clearHistory": "Clear watch history",
        "settings.account": "Account",
        "settings.about": "About",
        "settings.version": "Version",
        "settings.author": "Author",
        "settings.website": "Website",
        "settings.copyright": "Content rights",
        "settings.tagline": "XUANYIN · Culture you can hear",
        "settings.authorLine": "Author Leechuihui · https://github.com/Leechuihui",
        "settings.minutes": "%d min",
        "settings.off": "Off"
    ]

    static let es: [String: String] = [
        "player.noAudio": "Sin audio para esta pista",
        "player.noAudioHint": "Esta pista no tiene archivo de audio. Escúchala en YouTube.",
        "settings.media": "Servidor multimedia",
        "settings.mediaSave": "Guardar",
        "settings.mediaSaved": "Guardado",
        "settings.mediaHint": "Introduce la URL de tu servidor multimedia para reproducir. Solo se guarda en este dispositivo.",
        "auth.badPassword": "Contraseña incorrecta",
        "auth.shortUsername": "El usuario debe tener al menos 3 caracteres",
        "auth.shortPassword": "La contraseña debe tener al menos 8 caracteres",
        "auth.exists": "Ese usuario ya existe",
        "tab.home": "Inicio",
        "tab.explore": "Explorar",
        "tab.library": "Biblioteca",
        "tab.search": "Buscar",
        "tab.settings": "Ajustes",

        "common.all": "Todo",
        "common.collapse": "Menos",
        "common.done": "Listo",
        "common.cancel": "Cancelar",
        "common.close": "Cerrar",
        "common.clear": "Borrar",
        "common.play": "Reproducir",
        "common.pause": "Pausa",
        "common.next": "Siguiente",
        "common.previous": "Anterior",
        "common.more": "Más",
        "common.retry": "Reintentar",
        "common.loading": "Cargando…",

        "home.title": "XUANYIN",
        "home.recommended": "Para ti",
        "home.quickPicks": "Selección rápida",

        "explore.title": "Explorar",
        "explore.mood.quiet": "Calma",
        "explore.mood.sleep": "Dormir",
        "explore.mood.focus": "Concentración",
        "explore.mood.tao": "Taoísta",
        "explore.mood.chant": "Canto",
        "explore.mood.folk": "Folk",

        "library.title": "Biblioteca",
        "library.playlists": "Listas",
        "library.channels": "Canales",
        "library.favorites": "Favoritos",
        "library.history": "Historial",
        "library.notifications": "Notificaciones",
        "library.filter.playlists": "Listas",
        "library.filter.songs": "Canciones",
        "library.filter.albums": "Álbumes",
        "library.filter.artists": "Artistas",
        "library.filter.downloaded": "Descargado",
        "library.playlistMeta": "Lista · %d pistas",
        "library.channelMeta": "Canal · %d vídeos",

        "search.title": "Buscar",
        "search.placeholder": "Buscar canciones, artistas, canales",
        "search.browse": "Explorar todo",
        "search.empty": "Sin resultados para «%@»",

        "player.nowPlaying": "Reproduciendo",
        "player.lyrics": "Letra",
        "player.queue": "Cola",
        "player.comments": "Comentarios",
        "player.upNext": "A continuación",
        "player.noLyrics": "Sin letra",
        "player.noLyricsHint": "Esta pista no tiene letra",
        "player.tags": "Etiquetas",
        "player.openInYouTube": "Abrir en YouTube",
        "player.queueCount": "%d pistas",
        "player.queueEmpty": "La cola está vacía",
        "player.queueEmptyHint": "Elige una pista en Inicio para empezar",
        "player.clearQueue": "Borrar",

        "comments.title": "Comentarios",
        "comments.empty": "Aún no hay comentarios",
        "comments.emptyHint": "Sé el primero en comentar",
        "comments.placeholder": "Añadir un comentario…",
        "comments.loginRequired": "Inicia sesión para comentar",

        "favorites.title": "Favoritos",
        "favorites.empty": "Aún no hay favoritos",
        "favorites.emptyHint": "Toca ♥ en el reproductor para guardar",

        "history.title": "Historial",
        "history.empty": "Aún no hay historial",
        "history.emptyHint": "Las pistas que reproduzcas aparecerán aquí",
        "history.clearConfirm": "¿Borrar todo el historial?",

        "notifications.title": "Notificaciones",
        "notifications.empty": "Sin notificaciones",
        "notifications.emptyHint": "Los mensajes nuevos aparecerán aquí",

        "channel.subscribe": "Suscribirse",
        "channel.subscribed": "Suscrito",
        "channel.meta": "%@ · %d vídeos",

        "playlist.playAll": "Reproducir todo",
        "playlist.meta": "%d pistas · %@",

        "account.title": "Cuenta",
        "account.notLoggedIn": "Sin sesión",
        "account.loginHint": "Inicia sesión para sincronizar favoritos, historial y suscripciones",
        "account.login": "Iniciar sesión / Registrarse",
        "account.logout": "Cerrar sesión",
        "account.logoutConfirm": "¿Cerrar sesión?",
        "account.favorites": "Favoritos",
        "account.history": "Historial",
        "account.notifications": "Notificaciones",

        "auth.login": "Iniciar sesión",
        "auth.register": "Registrarse",
        "auth.account": "Usuario o correo",
        "auth.email": "Correo",
        "auth.password": "Contraseña",
        "auth.remember": "Recordarme",
        "auth.loginHint": "Inicia sesión para sincronizar favoritos e historial",
        "auth.registerHint": "Crear una cuenta",
        "auth.toRegister": "¿Sin cuenta? Regístrate",
        "auth.toLogin": "¿Ya tienes cuenta? Inicia sesión",

        "settings.title": "Ajustes",
        "settings.playback": "Reproducción",
        "settings.autoplay": "Reproducir siguiente",
        "settings.background": "Audio en segundo plano",
        "settings.sleepTimer": "Temporizador",
        "settings.repeat": "Repetir",
        "settings.shuffle": "Aleatorio",
        "settings.repeat.off": "Desactivado",
        "settings.repeat.all": "Repetir todo",
        "settings.repeat.one": "Repetir una",
        "settings.audio": "Audio",
        "settings.highQuality": "Audio de alta calidad",
        "settings.cellular": "Reproducir con datos móviles",
        "settings.mute": "Silenciar",
        "settings.unmute": "Activar sonido",
        "settings.appearance": "Apariencia",
        "settings.showLyrics": "Mostrar acceso a letra",
        "settings.themeColor": "Color del tema",
        "settings.themeViolet": "Violeta",
        "settings.language": "Idioma",
        "settings.storage": "Almacenamiento",
        "settings.cacheSize": "Tamaño de caché",
        "settings.clearCache": "Borrar caché",
        "settings.clearHistory": "Borrar historial",
        "settings.account": "Cuenta",
        "settings.about": "Acerca de",
        "settings.version": "Versión",
        "settings.author": "Autor",
        "settings.website": "Sitio web",
        "settings.copyright": "Derechos de contenido",
        "settings.tagline": "XUANYIN · Cultura que se escucha",
        "settings.authorLine": "Autor Leechuihui · https://github.com/Leechuihui",
        "settings.minutes": "%d min",
        "settings.off": "Desactivado"
    ]

    static let ru: [String: String] = [
        "player.noAudio": "Нет аудио для этого трека",
        "player.noAudioHint": "Для этого трека нет аудиофайла. Слушайте на YouTube.",
        "settings.media": "Медиасервер",
        "settings.mediaSave": "Сохранить",
        "settings.mediaSaved": "Сохранено",
        "settings.mediaHint": "Укажите адрес своего медиасервера для воспроизведения. Хранится только на этом устройстве.",
        "auth.badPassword": "Неверный пароль",
        "auth.shortUsername": "Имя пользователя — не менее 3 символов",
        "auth.shortPassword": "Пароль — не менее 8 символов",
        "auth.exists": "Это имя уже занято",
        "tab.home": "Главная",
        "tab.explore": "Обзор",
        "tab.library": "Медиатека",
        "tab.search": "Поиск",
        "tab.settings": "Настройки",

        "common.all": "Все",
        "common.collapse": "Свернуть",
        "common.done": "Готово",
        "common.cancel": "Отмена",
        "common.close": "Закрыть",
        "common.clear": "Очистить",
        "common.play": "Играть",
        "common.pause": "Пауза",
        "common.next": "Следующий",
        "common.previous": "Предыдущий",
        "common.more": "Ещё",
        "common.retry": "Повторить",
        "common.loading": "Загрузка…",

        "home.title": "XUANYIN",
        "home.recommended": "Для вас",
        "home.quickPicks": "Быстрый выбор",

        "explore.title": "Обзор",
        "explore.mood.quiet": "Спокойствие",
        "explore.mood.sleep": "Сон",
        "explore.mood.focus": "Концентрация",
        "explore.mood.tao": "Даосская",
        "explore.mood.chant": "Пение",
        "explore.mood.folk": "Народная",

        "library.title": "Медиатека",
        "library.playlists": "Плейлисты",
        "library.channels": "Каналы",
        "library.favorites": "Избранное",
        "library.history": "История",
        "library.notifications": "Уведомления",
        "library.filter.playlists": "Плейлисты",
        "library.filter.songs": "Песни",
        "library.filter.albums": "Альбомы",
        "library.filter.artists": "Исполнители",
        "library.filter.downloaded": "Загружено",
        "library.playlistMeta": "Плейлист · %d треков",
        "library.channelMeta": "Канал · %d видео",

        "search.title": "Поиск",
        "search.placeholder": "Поиск песен, исполнителей, каналов",
        "search.browse": "Обзор всего",
        "search.empty": "Ничего не найдено по «%@»",

        "player.nowPlaying": "Сейчас играет",
        "player.lyrics": "Текст",
        "player.queue": "Очередь",
        "player.comments": "Комментарии",
        "player.upNext": "Далее",
        "player.noLyrics": "Нет текста",
        "player.noLyricsHint": "Для этого трека нет текста",
        "player.tags": "Теги",
        "player.openInYouTube": "Открыть в YouTube",
        "player.queueCount": "%d треков",
        "player.queueEmpty": "Очередь пуста",
        "player.queueEmptyHint": "Выберите трек на главной",
        "player.clearQueue": "Очистить",

        "comments.title": "Комментарии",
        "comments.empty": "Комментариев пока нет",
        "comments.emptyHint": "Будьте первым",
        "comments.placeholder": "Добавить комментарий…",
        "comments.loginRequired": "Войдите, чтобы комментировать",

        "favorites.title": "Избранное",
        "favorites.empty": "Пока нет избранного",
        "favorites.emptyHint": "Нажмите ♥ в плеере, чтобы сохранить",

        "history.title": "История",
        "history.empty": "История пуста",
        "history.emptyHint": "Прослушанные треки появятся здесь",
        "history.clearConfirm": "Очистить всю историю?",

        "notifications.title": "Уведомления",
        "notifications.empty": "Нет уведомлений",
        "notifications.emptyHint": "Новые сообщения появятся здесь",

        "channel.subscribe": "Подписаться",
        "channel.subscribed": "Вы подписаны",
        "channel.meta": "%@ · %d видео",

        "playlist.playAll": "Играть всё",
        "playlist.meta": "%d треков · %@",

        "account.title": "Аккаунт",
        "account.notLoggedIn": "Вы не вошли",
        "account.loginHint": "Войдите, чтобы синхронизировать избранное, историю и подписки",
        "account.login": "Войти / Регистрация",
        "account.logout": "Выйти",
        "account.logoutConfirm": "Выйти из аккаунта?",
        "account.favorites": "Избранное",
        "account.history": "История",
        "account.notifications": "Уведомления",

        "auth.login": "Войти",
        "auth.register": "Регистрация",
        "auth.account": "Имя пользователя или почта",
        "auth.email": "Почта",
        "auth.password": "Пароль",
        "auth.remember": "Запомнить меня",
        "auth.loginHint": "Войдите для синхронизации избранного и истории",
        "auth.registerHint": "Создать аккаунт",
        "auth.toRegister": "Нет аккаунта? Зарегистрируйтесь",
        "auth.toLogin": "Уже есть аккаунт? Войдите",

        "settings.title": "Настройки",
        "settings.playback": "Воспроизведение",
        "settings.autoplay": "Автовоспроизведение",
        "settings.background": "Фоновое аудио",
        "settings.sleepTimer": "Таймер сна",
        "settings.repeat": "Повтор",
        "settings.shuffle": "Перемешать",
        "settings.repeat.off": "Выкл.",
        "settings.repeat.all": "Повторять всё",
        "settings.repeat.one": "Повторять один",
        "settings.audio": "Аудио",
        "settings.highQuality": "Высокое качество",
        "settings.cellular": "Стриминг по мобильной сети",
        "settings.mute": "Без звука",
        "settings.unmute": "Включить звук",
        "settings.appearance": "Оформление",
        "settings.showLyrics": "Показывать вход в текст",
        "settings.themeColor": "Цвет темы",
        "settings.themeViolet": "Фиолетовый",
        "settings.language": "Язык",
        "settings.storage": "Хранилище",
        "settings.cacheSize": "Размер кэша",
        "settings.clearCache": "Очистить кэш",
        "settings.clearHistory": "Очистить историю",
        "settings.account": "Аккаунт",
        "settings.about": "О приложении",
        "settings.version": "Версия",
        "settings.author": "Автор",
        "settings.website": "Сайт",
        "settings.copyright": "Права на контент",
        "settings.tagline": "XUANYIN · Культура, которую слышно",
        "settings.authorLine": "Автор Leechuihui · https://github.com/Leechuihui",
        "settings.minutes": "%d мин",
        "settings.off": "Выкл."
    ]

    static let ja: [String: String] = [
        "player.noAudio": "この曲に音声がありません",
        "player.noAudioHint": "この曲には音声ファイルがありません。YouTube でお聴きください。",
        "settings.media": "メディアサーバー",
        "settings.mediaSave": "保存",
        "settings.mediaSaved": "保存しました",
        "settings.mediaHint": "再生するには自分のメディアサーバーの URL を入力してください。この端末にのみ保存されます。",
        "auth.badPassword": "パスワードが正しくありません",
        "auth.shortUsername": "ユーザー名は3文字以上にしてください",
        "auth.shortPassword": "パスワードは8文字以上にしてください",
        "auth.exists": "このユーザー名は既に使われています",
        "tab.home": "ホーム",
        "tab.explore": "探索",
        "tab.library": "ライブラリ",
        "tab.search": "検索",
        "tab.settings": "設定",

        "common.all": "すべて",
        "common.collapse": "閉じる",
        "common.done": "完了",
        "common.cancel": "キャンセル",
        "common.close": "閉じる",
        "common.clear": "クリア",
        "common.play": "再生",
        "common.pause": "一時停止",
        "common.next": "次へ",
        "common.previous": "前へ",
        "common.more": "その他",
        "common.retry": "再試行",
        "common.loading": "読み込み中…",

        "home.title": "玄音台",
        "home.recommended": "あなたへのおすすめ",
        "home.quickPicks": "クイック選択",

        "explore.title": "探索",
        "explore.mood.quiet": "静けさ",
        "explore.mood.sleep": "睡眠",
        "explore.mood.focus": "集中",
        "explore.mood.tao": "道教音楽",
        "explore.mood.chant": "梵唄",
        "explore.mood.folk": "民族音楽",

        "library.title": "ライブラリ",
        "library.playlists": "プレイリスト",
        "library.channels": "チャンネル",
        "library.favorites": "お気に入り",
        "library.history": "再生履歴",
        "library.notifications": "通知",
        "library.filter.playlists": "プレイリスト",
        "library.filter.songs": "曲",
        "library.filter.albums": "アルバム",
        "library.filter.artists": "アーティスト",
        "library.filter.downloaded": "ダウンロード済み",
        "library.playlistMeta": "プレイリスト · %d 曲",
        "library.channelMeta": "チャンネル · %d 本",

        "search.title": "検索",
        "search.placeholder": "曲、アーティスト、チャンネルを検索",
        "search.browse": "すべて見る",
        "search.empty": "「%@」の結果はありません",

        "player.nowPlaying": "再生中",
        "player.lyrics": "歌詞",
        "player.queue": "再生キュー",
        "player.comments": "コメント",
        "player.upNext": "次の曲",
        "player.noLyrics": "歌詞なし",
        "player.noLyricsHint": "この曲には歌詞がありません",
        "player.tags": "タグ",
        "player.openInYouTube": "YouTube で開く",
        "player.queueCount": "全 %d 曲",
        "player.queueEmpty": "キューは空です",
        "player.queueEmptyHint": "ホームから曲を選んでください",
        "player.clearQueue": "クリア",

        "comments.title": "コメント",
        "comments.empty": "コメントはまだありません",
        "comments.emptyHint": "最初のコメントを書いてみましょう",
        "comments.placeholder": "コメントを追加…",
        "comments.loginRequired": "コメントするにはログインしてください",

        "favorites.title": "お気に入り",
        "favorites.empty": "お気に入りはまだありません",
        "favorites.emptyHint": "プレーヤーで ♥ をタップして保存",

        "history.title": "再生履歴",
        "history.empty": "履歴はまだありません",
        "history.emptyHint": "再生した曲がここに表示されます",
        "history.clearConfirm": "再生履歴をすべて削除しますか？",

        "notifications.title": "通知",
        "notifications.empty": "通知はありません",
        "notifications.emptyHint": "新しいメッセージがここに表示されます",

        "channel.subscribe": "登録",
        "channel.subscribed": "登録済み",
        "channel.meta": "%@ · %d 本",

        "playlist.playAll": "すべて再生",
        "playlist.meta": "%d 曲 · %@",

        "account.title": "アカウント",
        "account.notLoggedIn": "未ログイン",
        "account.loginHint": "ログインするとお気に入り・履歴・登録が同期されます",
        "account.login": "ログイン / 新規登録",
        "account.logout": "ログアウト",
        "account.logoutConfirm": "ログアウトしますか？",
        "account.favorites": "お気に入り",
        "account.history": "履歴",
        "account.notifications": "通知",

        "auth.login": "ログイン",
        "auth.register": "新規登録",
        "auth.account": "ユーザー名またはメール",
        "auth.email": "メール",
        "auth.password": "パスワード",
        "auth.remember": "ログイン状態を保持",
        "auth.loginHint": "ログインしてお気に入りと履歴を同期",
        "auth.registerHint": "アカウントを作成",
        "auth.toRegister": "アカウントをお持ちでない方は新規登録",
        "auth.toLogin": "すでにアカウントをお持ちの方はログイン",

        "settings.title": "設定",
        "settings.playback": "再生",
        "settings.autoplay": "次の曲を自動再生",
        "settings.background": "バックグラウンド再生",
        "settings.sleepTimer": "スリープタイマー",
        "settings.repeat": "リピート",
        "settings.shuffle": "シャッフル",
        "settings.repeat.off": "オフ",
        "settings.repeat.all": "全曲リピート",
        "settings.repeat.one": "1曲リピート",
        "settings.audio": "オーディオ",
        "settings.highQuality": "高音質",
        "settings.cellular": "モバイル通信で再生",
        "settings.mute": "ミュート",
        "settings.unmute": "ミュート解除",
        "settings.appearance": "外観",
        "settings.showLyrics": "歌詞ボタンを表示",
        "settings.themeColor": "テーマカラー",
        "settings.themeViolet": "バイオレット",
        "settings.language": "言語",
        "settings.storage": "ストレージ",
        "settings.cacheSize": "キャッシュサイズ",
        "settings.clearCache": "キャッシュを削除",
        "settings.clearHistory": "再生履歴を削除",
        "settings.account": "アカウント",
        "settings.about": "このアプリについて",
        "settings.version": "バージョン",
        "settings.author": "作者",
        "settings.website": "公式サイト",
        "settings.copyright": "コンテンツ権利",
        "settings.tagline": "玄音台 · 聴ける文化",
        "settings.authorLine": "作者 Leechuihui · https://github.com/Leechuihui",
        "settings.minutes": "%d 分",
        "settings.off": "オフ"
    ]

    static let fr: [String: String] = [
        "player.noAudio": "Pas d'audio pour ce titre",
        "player.noAudioHint": "Ce titre n'a pas de fichier audio. Écoutez-le sur YouTube.",
        "settings.media": "Serveur multimédia",
        "settings.mediaSave": "Enregistrer",
        "settings.mediaSaved": "Enregistré",
        "settings.mediaHint": "Saisissez l URL de votre serveur multimédia pour activer la lecture. Stockée uniquement sur cet appareil.",
        "auth.badPassword": "Mot de passe incorrect",
        "auth.shortUsername": "Le nom doit contenir au moins 3 caractères",
        "auth.shortPassword": "Le mot de passe doit contenir au moins 8 caractères",
        "auth.exists": "Ce nom est déjà pris",
        "tab.home": "Accueil",
        "tab.explore": "Explorer",
        "tab.library": "Bibliothèque",
        "tab.search": "Rechercher",
        "tab.settings": "Réglages",

        "common.all": "Tout",
        "common.collapse": "Réduire",
        "common.done": "Terminé",
        "common.cancel": "Annuler",
        "common.close": "Fermer",
        "common.clear": "Effacer",
        "common.play": "Lire",
        "common.pause": "Pause",
        "common.next": "Suivant",
        "common.previous": "Précédent",
        "common.more": "Plus",
        "common.retry": "Réessayer",
        "common.loading": "Chargement…",

        "home.title": "XUANYIN",
        "home.recommended": "Pour vous",
        "home.quickPicks": "Sélection rapide",

        "explore.title": "Explorer",
        "explore.mood.quiet": "Calme",
        "explore.mood.sleep": "Sommeil",
        "explore.mood.focus": "Concentration",
        "explore.mood.tao": "Taoïste",
        "explore.mood.chant": "Chant",
        "explore.mood.folk": "Traditionnel",

        "library.title": "Bibliothèque",
        "library.playlists": "Playlists",
        "library.channels": "Chaînes",
        "library.favorites": "Favoris",
        "library.history": "Historique",
        "library.notifications": "Notifications",
        "library.filter.playlists": "Playlists",
        "library.filter.songs": "Titres",
        "library.filter.albums": "Albums",
        "library.filter.artists": "Artistes",
        "library.filter.downloaded": "Téléchargés",
        "library.playlistMeta": "Playlist · %d titres",
        "library.channelMeta": "Chaîne · %d vidéos",

        "search.title": "Rechercher",
        "search.placeholder": "Rechercher titres, artistes, chaînes",
        "search.browse": "Tout parcourir",
        "search.empty": "Aucun résultat pour « %@ »",

        "player.nowPlaying": "Lecture en cours",
        "player.lyrics": "Paroles",
        "player.queue": "File d'attente",
        "player.comments": "Commentaires",
        "player.upNext": "À suivre",
        "player.noLyrics": "Pas de paroles",
        "player.noLyricsHint": "Ce titre n'a pas de paroles",
        "player.tags": "Étiquettes",
        "player.openInYouTube": "Ouvrir dans YouTube",
        "player.queueCount": "%d titres",
        "player.queueEmpty": "La file est vide",
        "player.queueEmptyHint": "Choisissez un titre dans Accueil",
        "player.clearQueue": "Effacer",

        "comments.title": "Commentaires",
        "comments.empty": "Aucun commentaire",
        "comments.emptyHint": "Soyez le premier à commenter",
        "comments.placeholder": "Ajouter un commentaire…",
        "comments.loginRequired": "Connectez-vous pour commenter",

        "favorites.title": "Favoris",
        "favorites.empty": "Aucun favori",
        "favorites.emptyHint": "Touchez ♥ dans le lecteur pour enregistrer",

        "history.title": "Historique",
        "history.empty": "Aucun historique",
        "history.emptyHint": "Les titres écoutés apparaîtront ici",
        "history.clearConfirm": "Effacer tout l'historique ?",

        "notifications.title": "Notifications",
        "notifications.empty": "Aucune notification",
        "notifications.emptyHint": "Les nouveaux messages apparaîtront ici",

        "channel.subscribe": "S'abonner",
        "channel.subscribed": "Abonné",
        "channel.meta": "%@ · %d vidéos",

        "playlist.playAll": "Tout lire",
        "playlist.meta": "%d titres · %@",

        "account.title": "Compte",
        "account.notLoggedIn": "Non connecté",
        "account.loginHint": "Connectez-vous pour synchroniser favoris, historique et abonnements",
        "account.login": "Connexion / Inscription",
        "account.logout": "Se déconnecter",
        "account.logoutConfirm": "Se déconnecter du compte ?",
        "account.favorites": "Favoris",
        "account.history": "Historique",
        "account.notifications": "Notifications",

        "auth.login": "Connexion",
        "auth.register": "Inscription",
        "auth.account": "Nom d'utilisateur ou e-mail",
        "auth.email": "E-mail",
        "auth.password": "Mot de passe",
        "auth.remember": "Se souvenir de moi",
        "auth.loginHint": "Connectez-vous pour synchroniser favoris et historique",
        "auth.registerHint": "Créer un compte",
        "auth.toRegister": "Pas de compte ? Inscrivez-vous",
        "auth.toLogin": "Déjà un compte ? Connectez-vous",

        "settings.title": "Réglages",
        "settings.playback": "Lecture",
        "settings.autoplay": "Lecture automatique",
        "settings.background": "Audio en arrière-plan",
        "settings.sleepTimer": "Minuteur de sommeil",
        "settings.repeat": "Répéter",
        "settings.shuffle": "Aléatoire",
        "settings.repeat.off": "Désactivé",
        "settings.repeat.all": "Tout répéter",
        "settings.repeat.one": "Répéter un titre",
        "settings.audio": "Audio",
        "settings.highQuality": "Audio haute qualité",
        "settings.cellular": "Lecture sur réseau mobile",
        "settings.mute": "Couper le son",
        "settings.unmute": "Rétablir le son",
        "settings.appearance": "Apparence",
        "settings.showLyrics": "Afficher l'accès aux paroles",
        "settings.themeColor": "Couleur du thème",
        "settings.themeViolet": "Violet",
        "settings.language": "Langue",
        "settings.storage": "Stockage",
        "settings.cacheSize": "Taille du cache",
        "settings.clearCache": "Vider le cache",
        "settings.clearHistory": "Effacer l'historique",
        "settings.account": "Compte",
        "settings.about": "À propos",
        "settings.version": "Version",
        "settings.author": "Auteur",
        "settings.website": "Site web",
        "settings.copyright": "Droits du contenu",
        "settings.tagline": "XUANYIN · Une culture qui s'écoute",
        "settings.authorLine": "Auteur Leechuihui · https://github.com/Leechuihui",
        "settings.minutes": "%d min",
        "settings.off": "Désactivé"
    ]
}

// MARK: - SwiftUI helper

/// Shorthand used throughout the views: `L("tab.home")`.
@MainActor
func L(_ key: String) -> String {
    Localizer.shared.t(key)
}

/// Formatted lookup, e.g. `L("library.playlistMeta", 5)`.
@MainActor
func L(_ key: String, _ args: CVarArg...) -> String {
    String(format: Localizer.shared.t(key), arguments: args)
}
