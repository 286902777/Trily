import Foundation
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif
#if canImport(SwiftUI)
import SwiftUI
#endif
#if canImport(DeveloperToolsSupport)
import DeveloperToolsSupport
#endif

#if SWIFT_PACKAGE
private let resourceBundle = Foundation.Bundle.module
#else
private class ResourceBundleClass {}
private let resourceBundle = Foundation.Bundle(for: ResourceBundleClass.self)
#endif

// MARK: - Color Symbols -

@available(iOS 11.0, macOS 10.13, tvOS 11.0, *)
extension ColorResource {

}

// MARK: - Image Symbols -

@available(iOS 11.0, macOS 10.7, tvOS 11.0, *)
extension ImageResource {

    /// The "Ciana" asset catalog image resource.
    static let ciana = ImageResource(name: "Ciana", bundle: resourceBundle)

    /// The "Ciana001" asset catalog image resource.
    static let ciana001 = ImageResource(name: "Ciana001", bundle: resourceBundle)

    /// The "Elena" asset catalog image resource.
    static let elena = ImageResource(name: "Elena", bundle: resourceBundle)

    /// The "Elena001" asset catalog image resource.
    static let elena001 = ImageResource(name: "Elena001", bundle: resourceBundle)

    /// The "Elena002" asset catalog image resource.
    static let elena002 = ImageResource(name: "Elena002", bundle: resourceBundle)

    /// The "Hazel" asset catalog image resource.
    static let hazel = ImageResource(name: "Hazel", bundle: resourceBundle)

    /// The "Hazel001" asset catalog image resource.
    static let hazel001 = ImageResource(name: "Hazel001", bundle: resourceBundle)

    /// The "John" asset catalog image resource.
    static let john = ImageResource(name: "John", bundle: resourceBundle)

    /// The "John001" asset catalog image resource.
    static let john001 = ImageResource(name: "John001", bundle: resourceBundle)

    /// The "John002" asset catalog image resource.
    static let john002 = ImageResource(name: "John002", bundle: resourceBundle)

    /// The "Kai" asset catalog image resource.
    static let kai = ImageResource(name: "Kai", bundle: resourceBundle)

    /// The "Kai001" asset catalog image resource.
    static let kai001 = ImageResource(name: "Kai001", bundle: resourceBundle)

    /// The "Kai002" asset catalog image resource.
    static let kai002 = ImageResource(name: "Kai002", bundle: resourceBundle)

    /// The "Maya" asset catalog image resource.
    static let maya = ImageResource(name: "Maya", bundle: resourceBundle)

    /// The "Maya001" asset catalog image resource.
    static let maya001 = ImageResource(name: "Maya001", bundle: resourceBundle)

    /// The "Maya002" asset catalog image resource.
    static let maya002 = ImageResource(name: "Maya002", bundle: resourceBundle)

    /// The "Maya003" asset catalog image resource.
    static let maya003 = ImageResource(name: "Maya003", bundle: resourceBundle)

    /// The "artboard_02" asset catalog image resource.
    static let artboard02 = ImageResource(name: "artboard_02", bundle: resourceBundle)

    /// The "artboard_04" asset catalog image resource.
    static let artboard04 = ImageResource(name: "artboard_04", bundle: resourceBundle)

    /// The "artboard_05" asset catalog image resource.
    static let artboard05 = ImageResource(name: "artboard_05", bundle: resourceBundle)

    /// The "artboard_06" asset catalog image resource.
    static let artboard06 = ImageResource(name: "artboard_06", bundle: resourceBundle)

    /// The "artboard_07" asset catalog image resource.
    static let artboard07 = ImageResource(name: "artboard_07", bundle: resourceBundle)

    /// The "artboard_09" asset catalog image resource.
    static let artboard09 = ImageResource(name: "artboard_09", bundle: resourceBundle)

    /// The "artboard_25" asset catalog image resource.
    static let artboard25 = ImageResource(name: "artboard_25", bundle: resourceBundle)

    /// The "back_btn" asset catalog image resource.
    static let backBtn = ImageResource(name: "back_btn", bundle: resourceBundle)

    /// The "black_more" asset catalog image resource.
    static let blackMore = ImageResource(name: "black_more", bundle: resourceBundle)

    /// The "c_bg" asset catalog image resource.
    static let cBg = ImageResource(name: "c_bg", bundle: resourceBundle)

    /// The "com_cell_more" asset catalog image resource.
    static let comCellMore = ImageResource(name: "com_cell_more", bundle: resourceBundle)

    /// The "conversation_bg" asset catalog image resource.
    static let conversationBg = ImageResource(name: "conversation_bg", bundle: resourceBundle)

    /// The "conversation_cell_c" asset catalog image resource.
    static let conversationCellC = ImageResource(name: "conversation_cell_c", bundle: resourceBundle)

    /// The "conversation_icon" asset catalog image resource.
    static let conversationIcon = ImageResource(name: "conversation_icon", bundle: resourceBundle)

    /// The "conversation_v_b" asset catalog image resource.
    static let conversationVB = ImageResource(name: "conversation_v_b", bundle: resourceBundle)

    /// The "delete_icon" asset catalog image resource.
    static let deleteIcon = ImageResource(name: "delete_icon", bundle: resourceBundle)

    /// The "down" asset catalog image resource.
    static let down = ImageResource(name: "down", bundle: resourceBundle)

    /// The "eula" asset catalog image resource.
    static let eula = ImageResource(name: "eula", bundle: resourceBundle)

    /// The "eula_bg" asset catalog image resource.
    static let eulaBg = ImageResource(name: "eula_bg", bundle: resourceBundle)

    /// The "forget_ps" asset catalog image resource.
    static let forgetPs = ImageResource(name: "forget_ps", bundle: resourceBundle)

    /// The "gril" asset catalog image resource.
    static let gril = ImageResource(name: "gril", bundle: resourceBundle)

    /// The "group_02" asset catalog image resource.
    static let group02 = ImageResource(name: "group_02", bundle: resourceBundle)

    /// The "group_03" asset catalog image resource.
    static let group03 = ImageResource(name: "group_03", bundle: resourceBundle)

    /// The "group_04" asset catalog image resource.
    static let group04 = ImageResource(name: "group_04", bundle: resourceBundle)

    /// The "group_05" asset catalog image resource.
    static let group05 = ImageResource(name: "group_05", bundle: resourceBundle)

    /// The "group_06" asset catalog image resource.
    static let group06 = ImageResource(name: "group_06", bundle: resourceBundle)

    /// The "group_07" asset catalog image resource.
    static let group07 = ImageResource(name: "group_07", bundle: resourceBundle)

    /// The "group_08" asset catalog image resource.
    static let group08 = ImageResource(name: "group_08", bundle: resourceBundle)

    /// The "group_09" asset catalog image resource.
    static let group09 = ImageResource(name: "group_09", bundle: resourceBundle)

    /// The "group_10" asset catalog image resource.
    static let group10 = ImageResource(name: "group_10", bundle: resourceBundle)

    /// The "group_11" asset catalog image resource.
    static let group11 = ImageResource(name: "group_11", bundle: resourceBundle)

    /// The "group_12" asset catalog image resource.
    static let group12 = ImageResource(name: "group_12", bundle: resourceBundle)

    /// The "group_13" asset catalog image resource.
    static let group13 = ImageResource(name: "group_13", bundle: resourceBundle)

    /// The "group_14" asset catalog image resource.
    static let group14 = ImageResource(name: "group_14", bundle: resourceBundle)

    /// The "group_16" asset catalog image resource.
    static let group16 = ImageResource(name: "group_16", bundle: resourceBundle)

    /// The "group_17" asset catalog image resource.
    static let group17 = ImageResource(name: "group_17", bundle: resourceBundle)

    /// The "group_18" asset catalog image resource.
    static let group18 = ImageResource(name: "group_18", bundle: resourceBundle)

    /// The "group_19" asset catalog image resource.
    static let group19 = ImageResource(name: "group_19", bundle: resourceBundle)

    /// The "group_20" asset catalog image resource.
    static let group20 = ImageResource(name: "group_20", bundle: resourceBundle)

    /// The "group_21" asset catalog image resource.
    static let group21 = ImageResource(name: "group_21", bundle: resourceBundle)

    /// The "home_avatar" asset catalog image resource.
    static let homeAvatar = ImageResource(name: "home_avatar", bundle: resourceBundle)

    /// The "home_reaction_castle" asset catalog image resource.
    static let homeReactionCastle = ImageResource(name: "home_reaction_castle", bundle: resourceBundle)

    /// The "home_reaction_park" asset catalog image resource.
    static let homeReactionPark = ImageResource(name: "home_reaction_park", bundle: resourceBundle)

    /// The "home_reaction_pool" asset catalog image resource.
    static let homeReactionPool = ImageResource(name: "home_reaction_pool", bundle: resourceBundle)

    /// The "home_reaction_sunset" asset catalog image resource.
    static let homeReactionSunset = ImageResource(name: "home_reaction_sunset", bundle: resourceBundle)

    /// The "icon_more_nav" asset catalog image resource.
    static let iconMoreNav = ImageResource(name: "icon_more_nav", bundle: resourceBundle)

    /// The "image" asset catalog image resource.
    static let image = ImageResource(name: "image", bundle: resourceBundle)

    /// The "image_01" asset catalog image resource.
    static let image01 = ImageResource(name: "image_01", bundle: resourceBundle)

    /// The "log_in_icon" asset catalog image resource.
    static let logInIcon = ImageResource(name: "log_in_icon", bundle: resourceBundle)

    /// The "login_icon" asset catalog image resource.
    static let loginIcon = ImageResource(name: "login_icon", bundle: resourceBundle)

    /// The "logo_top" asset catalog image resource.
    static let logoTop = ImageResource(name: "logo_top", bundle: resourceBundle)

    /// The "man" asset catalog image resource.
    static let man = ImageResource(name: "man", bundle: resourceBundle)

    /// The "mask_group" asset catalog image resource.
    static let maskGroup = ImageResource(name: "mask_group", bundle: resourceBundle)

    /// The "other_conversation" asset catalog image resource.
    static let otherConversation = ImageResource(name: "other_conversation", bundle: resourceBundle)

    /// The "pause" asset catalog image resource.
    static let pause = ImageResource(name: "pause", bundle: resourceBundle)

    /// The "photo_nav" asset catalog image resource.
    static let photoNav = ImageResource(name: "photo_nav", bundle: resourceBundle)

    /// The "play" asset catalog image resource.
    static let play = ImageResource(name: "play", bundle: resourceBundle)

    /// The "pople_bg" asset catalog image resource.
    static let popleBg = ImageResource(name: "pople_bg", bundle: resourceBundle)

    /// The "re_bg" asset catalog image resource.
    static let reBg = ImageResource(name: "re_bg", bundle: resourceBundle)

    /// The "re_icon" asset catalog image resource.
    static let reIcon = ImageResource(name: "re_icon", bundle: resourceBundle)

    /// The "reaction" asset catalog image resource.
    static let reaction = ImageResource(name: "reaction", bundle: resourceBundle)

    /// The "reaction_un" asset catalog image resource.
    static let reactionUn = ImageResource(name: "reaction_un", bundle: resourceBundle)

    /// The "rectangle_04" asset catalog image resource.
    static let rectangle04 = ImageResource(name: "rectangle_04", bundle: resourceBundle)

    /// The "rectangle_11" asset catalog image resource.
    static let rectangle11 = ImageResource(name: "rectangle_11", bundle: resourceBundle)

    /// The "s_bg" asset catalog image resource.
    static let sBg = ImageResource(name: "s_bg", bundle: resourceBundle)

    /// The "select_dia" asset catalog image resource.
    static let selectDia = ImageResource(name: "select_dia", bundle: resourceBundle)

    /// The "select_dia_un" asset catalog image resource.
    static let selectDiaUn = ImageResource(name: "select_dia_un", bundle: resourceBundle)

    /// The "send" asset catalog image resource.
    static let send = ImageResource(name: "send", bundle: resourceBundle)

    /// The "sign_up" asset catalog image resource.
    static let signUp = ImageResource(name: "sign_up", bundle: resourceBundle)

    /// The "star" asset catalog image resource.
    static let star = ImageResource(name: "star", bundle: resourceBundle)

    /// The "star_icon" asset catalog image resource.
    static let starIcon = ImageResource(name: "star_icon", bundle: resourceBundle)

    /// The "v_p" asset catalog image resource.
    static let vP = ImageResource(name: "v_p", bundle: resourceBundle)

    /// The "video_nav" asset catalog image resource.
    static let videoNav = ImageResource(name: "video_nav", bundle: resourceBundle)

}

// MARK: - Color Symbol Extensions -

#if canImport(AppKit)
@available(macOS 10.13, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

}
#endif

#if canImport(UIKit)
@available(iOS 11.0, tvOS 11.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

}
#endif

#if canImport(SwiftUI)
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension SwiftUI.Color {

}

@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

}
#endif

// MARK: - Image Symbol Extensions -

#if canImport(AppKit)
@available(macOS 10.7, *)
@available(macCatalyst, unavailable)
extension AppKit.NSImage {

    /// The "Ciana" asset catalog image.
    static var ciana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .ciana)
#else
        .init()
#endif
    }

    /// The "Ciana001" asset catalog image.
    static var ciana001: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .ciana001)
#else
        .init()
#endif
    }

    /// The "Elena" asset catalog image.
    static var elena: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .elena)
#else
        .init()
#endif
    }

    /// The "Elena001" asset catalog image.
    static var elena001: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .elena001)
#else
        .init()
#endif
    }

    /// The "Elena002" asset catalog image.
    static var elena002: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .elena002)
#else
        .init()
#endif
    }

    /// The "Hazel" asset catalog image.
    static var hazel: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .hazel)
#else
        .init()
#endif
    }

    /// The "Hazel001" asset catalog image.
    static var hazel001: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .hazel001)
#else
        .init()
#endif
    }

    /// The "John" asset catalog image.
    static var john: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .john)
#else
        .init()
#endif
    }

    /// The "John001" asset catalog image.
    static var john001: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .john001)
#else
        .init()
#endif
    }

    /// The "John002" asset catalog image.
    static var john002: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .john002)
#else
        .init()
#endif
    }

    /// The "Kai" asset catalog image.
    static var kai: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .kai)
#else
        .init()
#endif
    }

    /// The "Kai001" asset catalog image.
    static var kai001: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .kai001)
#else
        .init()
#endif
    }

    /// The "Kai002" asset catalog image.
    static var kai002: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .kai002)
#else
        .init()
#endif
    }

    /// The "Maya" asset catalog image.
    static var maya: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .maya)
#else
        .init()
#endif
    }

    /// The "Maya001" asset catalog image.
    static var maya001: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .maya001)
#else
        .init()
#endif
    }

    /// The "Maya002" asset catalog image.
    static var maya002: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .maya002)
#else
        .init()
#endif
    }

    /// The "Maya003" asset catalog image.
    static var maya003: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .maya003)
#else
        .init()
#endif
    }

    /// The "artboard_02" asset catalog image.
    static var artboard02: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .artboard02)
#else
        .init()
#endif
    }

    /// The "artboard_04" asset catalog image.
    static var artboard04: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .artboard04)
#else
        .init()
#endif
    }

    /// The "artboard_05" asset catalog image.
    static var artboard05: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .artboard05)
#else
        .init()
#endif
    }

    /// The "artboard_06" asset catalog image.
    static var artboard06: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .artboard06)
#else
        .init()
#endif
    }

    /// The "artboard_07" asset catalog image.
    static var artboard07: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .artboard07)
#else
        .init()
#endif
    }

    /// The "artboard_09" asset catalog image.
    static var artboard09: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .artboard09)
#else
        .init()
#endif
    }

    /// The "artboard_25" asset catalog image.
    static var artboard25: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .artboard25)
#else
        .init()
#endif
    }

    /// The "back_btn" asset catalog image.
    static var backBtn: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .backBtn)
#else
        .init()
#endif
    }

    /// The "black_more" asset catalog image.
    static var blackMore: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .blackMore)
#else
        .init()
#endif
    }

    /// The "c_bg" asset catalog image.
    static var cBg: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .cBg)
#else
        .init()
#endif
    }

    /// The "com_cell_more" asset catalog image.
    static var comCellMore: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .comCellMore)
#else
        .init()
#endif
    }

    /// The "conversation_bg" asset catalog image.
    static var conversationBg: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .conversationBg)
#else
        .init()
#endif
    }

    /// The "conversation_cell_c" asset catalog image.
    static var conversationCellC: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .conversationCellC)
#else
        .init()
#endif
    }

    /// The "conversation_icon" asset catalog image.
    static var conversationIcon: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .conversationIcon)
#else
        .init()
#endif
    }

    /// The "conversation_v_b" asset catalog image.
    static var conversationVB: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .conversationVB)
#else
        .init()
#endif
    }

    /// The "delete_icon" asset catalog image.
    static var deleteIcon: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .deleteIcon)
#else
        .init()
#endif
    }

    /// The "down" asset catalog image.
    static var down: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .down)
#else
        .init()
#endif
    }

    /// The "eula" asset catalog image.
    static var eula: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .eula)
#else
        .init()
#endif
    }

    /// The "eula_bg" asset catalog image.
    static var eulaBg: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .eulaBg)
#else
        .init()
#endif
    }

    /// The "forget_ps" asset catalog image.
    static var forgetPs: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .forgetPs)
#else
        .init()
#endif
    }

    /// The "gril" asset catalog image.
    static var gril: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gril)
#else
        .init()
#endif
    }

    /// The "group_02" asset catalog image.
    static var group02: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group02)
#else
        .init()
#endif
    }

    /// The "group_03" asset catalog image.
    static var group03: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group03)
#else
        .init()
#endif
    }

    /// The "group_04" asset catalog image.
    static var group04: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group04)
#else
        .init()
#endif
    }

    /// The "group_05" asset catalog image.
    static var group05: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group05)
#else
        .init()
#endif
    }

    /// The "group_06" asset catalog image.
    static var group06: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group06)
#else
        .init()
#endif
    }

    /// The "group_07" asset catalog image.
    static var group07: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group07)
#else
        .init()
#endif
    }

    /// The "group_08" asset catalog image.
    static var group08: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group08)
#else
        .init()
#endif
    }

    /// The "group_09" asset catalog image.
    static var group09: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group09)
#else
        .init()
#endif
    }

    /// The "group_10" asset catalog image.
    static var group10: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group10)
#else
        .init()
#endif
    }

    /// The "group_11" asset catalog image.
    static var group11: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group11)
#else
        .init()
#endif
    }

    /// The "group_12" asset catalog image.
    static var group12: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group12)
#else
        .init()
#endif
    }

    /// The "group_13" asset catalog image.
    static var group13: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group13)
#else
        .init()
#endif
    }

    /// The "group_14" asset catalog image.
    static var group14: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group14)
#else
        .init()
#endif
    }

    /// The "group_16" asset catalog image.
    static var group16: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group16)
#else
        .init()
#endif
    }

    /// The "group_17" asset catalog image.
    static var group17: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group17)
#else
        .init()
#endif
    }

    /// The "group_18" asset catalog image.
    static var group18: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group18)
#else
        .init()
#endif
    }

    /// The "group_19" asset catalog image.
    static var group19: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group19)
#else
        .init()
#endif
    }

    /// The "group_20" asset catalog image.
    static var group20: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group20)
#else
        .init()
#endif
    }

    /// The "group_21" asset catalog image.
    static var group21: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .group21)
#else
        .init()
#endif
    }

    /// The "home_avatar" asset catalog image.
    static var homeAvatar: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .homeAvatar)
#else
        .init()
#endif
    }

    /// The "home_reaction_castle" asset catalog image.
    static var homeReactionCastle: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .homeReactionCastle)
#else
        .init()
#endif
    }

    /// The "home_reaction_park" asset catalog image.
    static var homeReactionPark: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .homeReactionPark)
#else
        .init()
#endif
    }

    /// The "home_reaction_pool" asset catalog image.
    static var homeReactionPool: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .homeReactionPool)
#else
        .init()
#endif
    }

    /// The "home_reaction_sunset" asset catalog image.
    static var homeReactionSunset: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .homeReactionSunset)
#else
        .init()
#endif
    }

    /// The "icon_more_nav" asset catalog image.
    static var iconMoreNav: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .iconMoreNav)
#else
        .init()
#endif
    }

    /// The "image" asset catalog image.
    static var image: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .image)
#else
        .init()
#endif
    }

    /// The "image_01" asset catalog image.
    static var image01: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .image01)
#else
        .init()
#endif
    }

    /// The "log_in_icon" asset catalog image.
    static var logInIcon: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .logInIcon)
#else
        .init()
#endif
    }

    /// The "login_icon" asset catalog image.
    static var loginIcon: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .loginIcon)
#else
        .init()
#endif
    }

    /// The "logo_top" asset catalog image.
    static var logoTop: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .logoTop)
#else
        .init()
#endif
    }

    /// The "man" asset catalog image.
    static var man: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .man)
#else
        .init()
#endif
    }

    /// The "mask_group" asset catalog image.
    static var maskGroup: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .maskGroup)
#else
        .init()
#endif
    }

    /// The "other_conversation" asset catalog image.
    static var otherConversation: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .otherConversation)
#else
        .init()
#endif
    }

    /// The "pause" asset catalog image.
    static var pause: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .pause)
#else
        .init()
#endif
    }

    /// The "photo_nav" asset catalog image.
    static var photoNav: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoNav)
#else
        .init()
#endif
    }

    /// The "play" asset catalog image.
    static var play: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .play)
#else
        .init()
#endif
    }

    /// The "pople_bg" asset catalog image.
    static var popleBg: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .popleBg)
#else
        .init()
#endif
    }

    /// The "re_bg" asset catalog image.
    static var reBg: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .reBg)
#else
        .init()
#endif
    }

    /// The "re_icon" asset catalog image.
    static var reIcon: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .reIcon)
#else
        .init()
#endif
    }

    /// The "reaction" asset catalog image.
    static var reaction: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .reaction)
#else
        .init()
#endif
    }

    /// The "reaction_un" asset catalog image.
    static var reactionUn: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .reactionUn)
#else
        .init()
#endif
    }

    /// The "rectangle_04" asset catalog image.
    static var rectangle04: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .rectangle04)
#else
        .init()
#endif
    }

    /// The "rectangle_11" asset catalog image.
    static var rectangle11: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .rectangle11)
#else
        .init()
#endif
    }

    /// The "s_bg" asset catalog image.
    static var sBg: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .sBg)
#else
        .init()
#endif
    }

    /// The "select_dia" asset catalog image.
    static var selectDia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectDia)
#else
        .init()
#endif
    }

    /// The "select_dia_un" asset catalog image.
    static var selectDiaUn: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .selectDiaUn)
#else
        .init()
#endif
    }

    /// The "send" asset catalog image.
    static var send: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .send)
#else
        .init()
#endif
    }

    /// The "sign_up" asset catalog image.
    static var signUp: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .signUp)
#else
        .init()
#endif
    }

    /// The "star" asset catalog image.
    static var star: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .star)
#else
        .init()
#endif
    }

    /// The "star_icon" asset catalog image.
    static var starIcon: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .starIcon)
#else
        .init()
#endif
    }

    /// The "v_p" asset catalog image.
    static var vP: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .vP)
#else
        .init()
#endif
    }

    /// The "video_nav" asset catalog image.
    static var videoNav: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .videoNav)
#else
        .init()
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 11.0, tvOS 11.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    /// The "Ciana" asset catalog image.
    static var ciana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .ciana)
#else
        .init()
#endif
    }

    /// The "Ciana001" asset catalog image.
    static var ciana001: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .ciana001)
#else
        .init()
#endif
    }

    /// The "Elena" asset catalog image.
    static var elena: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .elena)
#else
        .init()
#endif
    }

    /// The "Elena001" asset catalog image.
    static var elena001: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .elena001)
#else
        .init()
#endif
    }

    /// The "Elena002" asset catalog image.
    static var elena002: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .elena002)
#else
        .init()
#endif
    }

    /// The "Hazel" asset catalog image.
    static var hazel: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .hazel)
#else
        .init()
#endif
    }

    /// The "Hazel001" asset catalog image.
    static var hazel001: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .hazel001)
#else
        .init()
#endif
    }

    /// The "John" asset catalog image.
    static var john: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .john)
#else
        .init()
#endif
    }

    /// The "John001" asset catalog image.
    static var john001: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .john001)
#else
        .init()
#endif
    }

    /// The "John002" asset catalog image.
    static var john002: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .john002)
#else
        .init()
#endif
    }

    /// The "Kai" asset catalog image.
    static var kai: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .kai)
#else
        .init()
#endif
    }

    /// The "Kai001" asset catalog image.
    static var kai001: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .kai001)
#else
        .init()
#endif
    }

    /// The "Kai002" asset catalog image.
    static var kai002: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .kai002)
#else
        .init()
#endif
    }

    /// The "Maya" asset catalog image.
    static var maya: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .maya)
#else
        .init()
#endif
    }

    /// The "Maya001" asset catalog image.
    static var maya001: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .maya001)
#else
        .init()
#endif
    }

    /// The "Maya002" asset catalog image.
    static var maya002: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .maya002)
#else
        .init()
#endif
    }

    /// The "Maya003" asset catalog image.
    static var maya003: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .maya003)
#else
        .init()
#endif
    }

    /// The "artboard_02" asset catalog image.
    static var artboard02: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .artboard02)
#else
        .init()
#endif
    }

    /// The "artboard_04" asset catalog image.
    static var artboard04: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .artboard04)
#else
        .init()
#endif
    }

    /// The "artboard_05" asset catalog image.
    static var artboard05: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .artboard05)
#else
        .init()
#endif
    }

    /// The "artboard_06" asset catalog image.
    static var artboard06: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .artboard06)
#else
        .init()
#endif
    }

    /// The "artboard_07" asset catalog image.
    static var artboard07: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .artboard07)
#else
        .init()
#endif
    }

    /// The "artboard_09" asset catalog image.
    static var artboard09: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .artboard09)
#else
        .init()
#endif
    }

    /// The "artboard_25" asset catalog image.
    static var artboard25: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .artboard25)
#else
        .init()
#endif
    }

    /// The "back_btn" asset catalog image.
    static var backBtn: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .backBtn)
#else
        .init()
#endif
    }

    /// The "black_more" asset catalog image.
    static var blackMore: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .blackMore)
#else
        .init()
#endif
    }

    /// The "c_bg" asset catalog image.
    static var cBg: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .cBg)
#else
        .init()
#endif
    }

    /// The "com_cell_more" asset catalog image.
    static var comCellMore: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .comCellMore)
#else
        .init()
#endif
    }

    /// The "conversation_bg" asset catalog image.
    static var conversationBg: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .conversationBg)
#else
        .init()
#endif
    }

    /// The "conversation_cell_c" asset catalog image.
    static var conversationCellC: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .conversationCellC)
#else
        .init()
#endif
    }

    /// The "conversation_icon" asset catalog image.
    static var conversationIcon: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .conversationIcon)
#else
        .init()
#endif
    }

    /// The "conversation_v_b" asset catalog image.
    static var conversationVB: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .conversationVB)
#else
        .init()
#endif
    }

    /// The "delete_icon" asset catalog image.
    static var deleteIcon: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .deleteIcon)
#else
        .init()
#endif
    }

    /// The "down" asset catalog image.
    static var down: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .down)
#else
        .init()
#endif
    }

    /// The "eula" asset catalog image.
    static var eula: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .eula)
#else
        .init()
#endif
    }

    /// The "eula_bg" asset catalog image.
    static var eulaBg: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .eulaBg)
#else
        .init()
#endif
    }

    /// The "forget_ps" asset catalog image.
    static var forgetPs: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .forgetPs)
#else
        .init()
#endif
    }

    /// The "gril" asset catalog image.
    static var gril: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gril)
#else
        .init()
#endif
    }

    /// The "group_02" asset catalog image.
    static var group02: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group02)
#else
        .init()
#endif
    }

    /// The "group_03" asset catalog image.
    static var group03: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group03)
#else
        .init()
#endif
    }

    /// The "group_04" asset catalog image.
    static var group04: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group04)
#else
        .init()
#endif
    }

    /// The "group_05" asset catalog image.
    static var group05: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group05)
#else
        .init()
#endif
    }

    /// The "group_06" asset catalog image.
    static var group06: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group06)
#else
        .init()
#endif
    }

    /// The "group_07" asset catalog image.
    static var group07: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group07)
#else
        .init()
#endif
    }

    /// The "group_08" asset catalog image.
    static var group08: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group08)
#else
        .init()
#endif
    }

    /// The "group_09" asset catalog image.
    static var group09: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group09)
#else
        .init()
#endif
    }

    /// The "group_10" asset catalog image.
    static var group10: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group10)
#else
        .init()
#endif
    }

    /// The "group_11" asset catalog image.
    static var group11: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group11)
#else
        .init()
#endif
    }

    /// The "group_12" asset catalog image.
    static var group12: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group12)
#else
        .init()
#endif
    }

    /// The "group_13" asset catalog image.
    static var group13: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group13)
#else
        .init()
#endif
    }

    /// The "group_14" asset catalog image.
    static var group14: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group14)
#else
        .init()
#endif
    }

    /// The "group_16" asset catalog image.
    static var group16: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group16)
#else
        .init()
#endif
    }

    /// The "group_17" asset catalog image.
    static var group17: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group17)
#else
        .init()
#endif
    }

    /// The "group_18" asset catalog image.
    static var group18: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group18)
#else
        .init()
#endif
    }

    /// The "group_19" asset catalog image.
    static var group19: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group19)
#else
        .init()
#endif
    }

    /// The "group_20" asset catalog image.
    static var group20: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group20)
#else
        .init()
#endif
    }

    /// The "group_21" asset catalog image.
    static var group21: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .group21)
#else
        .init()
#endif
    }

    /// The "home_avatar" asset catalog image.
    static var homeAvatar: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .homeAvatar)
#else
        .init()
#endif
    }

    /// The "home_reaction_castle" asset catalog image.
    static var homeReactionCastle: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .homeReactionCastle)
#else
        .init()
#endif
    }

    /// The "home_reaction_park" asset catalog image.
    static var homeReactionPark: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .homeReactionPark)
#else
        .init()
#endif
    }

    /// The "home_reaction_pool" asset catalog image.
    static var homeReactionPool: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .homeReactionPool)
#else
        .init()
#endif
    }

    /// The "home_reaction_sunset" asset catalog image.
    static var homeReactionSunset: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .homeReactionSunset)
#else
        .init()
#endif
    }

    /// The "icon_more_nav" asset catalog image.
    static var iconMoreNav: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .iconMoreNav)
#else
        .init()
#endif
    }

    /// The "image" asset catalog image.
    static var image: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .image)
#else
        .init()
#endif
    }

    /// The "image_01" asset catalog image.
    static var image01: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .image01)
#else
        .init()
#endif
    }

    /// The "log_in_icon" asset catalog image.
    static var logInIcon: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .logInIcon)
#else
        .init()
#endif
    }

    /// The "login_icon" asset catalog image.
    static var loginIcon: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .loginIcon)
#else
        .init()
#endif
    }

    /// The "logo_top" asset catalog image.
    static var logoTop: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .logoTop)
#else
        .init()
#endif
    }

    /// The "man" asset catalog image.
    static var man: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .man)
#else
        .init()
#endif
    }

    /// The "mask_group" asset catalog image.
    static var maskGroup: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .maskGroup)
#else
        .init()
#endif
    }

    /// The "other_conversation" asset catalog image.
    static var otherConversation: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .otherConversation)
#else
        .init()
#endif
    }

    /// The "pause" asset catalog image.
    static var pause: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .pause)
#else
        .init()
#endif
    }

    /// The "photo_nav" asset catalog image.
    static var photoNav: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoNav)
#else
        .init()
#endif
    }

    /// The "play" asset catalog image.
    static var play: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .play)
#else
        .init()
#endif
    }

    /// The "pople_bg" asset catalog image.
    static var popleBg: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .popleBg)
#else
        .init()
#endif
    }

    /// The "re_bg" asset catalog image.
    static var reBg: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .reBg)
#else
        .init()
#endif
    }

    /// The "re_icon" asset catalog image.
    static var reIcon: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .reIcon)
#else
        .init()
#endif
    }

    /// The "reaction" asset catalog image.
    static var reaction: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .reaction)
#else
        .init()
#endif
    }

    /// The "reaction_un" asset catalog image.
    static var reactionUn: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .reactionUn)
#else
        .init()
#endif
    }

    /// The "rectangle_04" asset catalog image.
    static var rectangle04: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .rectangle04)
#else
        .init()
#endif
    }

    /// The "rectangle_11" asset catalog image.
    static var rectangle11: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .rectangle11)
#else
        .init()
#endif
    }

    /// The "s_bg" asset catalog image.
    static var sBg: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .sBg)
#else
        .init()
#endif
    }

    /// The "select_dia" asset catalog image.
    static var selectDia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .selectDia)
#else
        .init()
#endif
    }

    /// The "select_dia_un" asset catalog image.
    static var selectDiaUn: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .selectDiaUn)
#else
        .init()
#endif
    }

    /// The "send" asset catalog image.
    static var send: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .send)
#else
        .init()
#endif
    }

    /// The "sign_up" asset catalog image.
    static var signUp: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .signUp)
#else
        .init()
#endif
    }

    /// The "star" asset catalog image.
    static var star: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .star)
#else
        .init()
#endif
    }

    /// The "star_icon" asset catalog image.
    static var starIcon: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .starIcon)
#else
        .init()
#endif
    }

    /// The "v_p" asset catalog image.
    static var vP: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .vP)
#else
        .init()
#endif
    }

    /// The "video_nav" asset catalog image.
    static var videoNav: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .videoNav)
#else
        .init()
#endif
    }

}
#endif

// MARK: - Thinnable Asset Support -

@available(iOS 11.0, macOS 10.13, tvOS 11.0, *)
@available(watchOS, unavailable)
extension ColorResource {

    private init?(thinnableName: Swift.String, bundle: Foundation.Bundle) {
#if canImport(AppKit) && os(macOS)
        if AppKit.NSColor(named: NSColor.Name(thinnableName), bundle: bundle) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#elseif canImport(UIKit) && !os(watchOS)
        if UIKit.UIColor(named: thinnableName, in: bundle, compatibleWith: nil) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}

#if canImport(UIKit)
@available(iOS 11.0, tvOS 11.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

    private convenience init?(thinnableResource: ColorResource?) {
#if !os(watchOS)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

#if canImport(SwiftUI)
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension SwiftUI.Color {

    private init?(thinnableResource: ColorResource?) {
        if let resource = thinnableResource {
            self.init(resource)
        } else {
            return nil
        }
    }

}

@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

    private init?(thinnableResource: ColorResource?) {
        if let resource = thinnableResource {
            self.init(resource)
        } else {
            return nil
        }
    }

}
#endif

@available(iOS 11.0, macOS 10.7, tvOS 11.0, *)
@available(watchOS, unavailable)
extension ImageResource {

    private init?(thinnableName: Swift.String, bundle: Foundation.Bundle) {
#if canImport(AppKit) && os(macOS)
        if bundle.image(forResource: NSImage.Name(thinnableName)) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#elseif canImport(UIKit) && !os(watchOS)
        if UIKit.UIImage(named: thinnableName, in: bundle, compatibleWith: nil) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}

#if canImport(AppKit)
@available(macOS 10.7, *)
@available(macCatalyst, unavailable)
extension AppKit.NSImage {

    private convenience init?(thinnableResource: ImageResource?) {
#if !targetEnvironment(macCatalyst)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 11.0, tvOS 11.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    private convenience init?(thinnableResource: ImageResource?) {
#if !os(watchOS)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

// MARK: - Backwards Deployment Support -

/// A color resource.
struct ColorResource: Swift.Hashable, Swift.Sendable {

    /// An asset catalog color resource name.
    fileprivate let name: Swift.String

    /// An asset catalog color resource bundle.
    fileprivate let bundle: Foundation.Bundle

    /// Initialize a `ColorResource` with `name` and `bundle`.
    init(name: Swift.String, bundle: Foundation.Bundle) {
        self.name = name
        self.bundle = bundle
    }

}

/// An image resource.
struct ImageResource: Swift.Hashable, Swift.Sendable {

    /// An asset catalog image resource name.
    fileprivate let name: Swift.String

    /// An asset catalog image resource bundle.
    fileprivate let bundle: Foundation.Bundle

    /// Initialize an `ImageResource` with `name` and `bundle`.
    init(name: Swift.String, bundle: Foundation.Bundle) {
        self.name = name
        self.bundle = bundle
    }

}

#if canImport(AppKit)
@available(macOS 10.13, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

    /// Initialize a `NSColor` with a color resource.
    convenience init(resource: ColorResource) {
        self.init(named: NSColor.Name(resource.name), bundle: resource.bundle)!
    }

}

protocol _ACResourceInitProtocol {}
extension AppKit.NSImage: _ACResourceInitProtocol {}

@available(macOS 10.7, *)
@available(macCatalyst, unavailable)
extension _ACResourceInitProtocol {

    /// Initialize a `NSImage` with an image resource.
    init(resource: ImageResource) {
        self = resource.bundle.image(forResource: NSImage.Name(resource.name))! as! Self
    }

}
#endif

#if canImport(UIKit)
@available(iOS 11.0, tvOS 11.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

    /// Initialize a `UIColor` with a color resource.
    convenience init(resource: ColorResource) {
#if !os(watchOS)
        self.init(named: resource.name, in: resource.bundle, compatibleWith: nil)!
#else
        self.init()
#endif
    }

}

@available(iOS 11.0, tvOS 11.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    /// Initialize a `UIImage` with an image resource.
    convenience init(resource: ImageResource) {
#if !os(watchOS)
        self.init(named: resource.name, in: resource.bundle, compatibleWith: nil)!
#else
        self.init()
#endif
    }

}
#endif

#if canImport(SwiftUI)
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension SwiftUI.Color {

    /// Initialize a `Color` with a color resource.
    init(_ resource: ColorResource) {
        self.init(resource.name, bundle: resource.bundle)
    }

}

@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension SwiftUI.Image {

    /// Initialize an `Image` with an image resource.
    init(_ resource: ImageResource) {
        self.init(resource.name, bundle: resource.bundle)
    }

}
#endif