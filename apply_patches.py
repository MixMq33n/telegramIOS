#!/usr/bin/env python3
"""Applies native UpGiw SkinChanger Swift patches to a Telegram-iOS checkout."""

import re
import shutil
import sys
from pathlib import Path

KIT_DIR = Path(__file__).resolve().parent
PATCHES_DIR = KIT_DIR / "patches"


def relax_warnings_as_errors(repo: Path) -> None:
    targets = [
        repo / "submodules/TelegramCore/BUILD",
        repo / "submodules/TelegramUI/BUILD",
        repo / "submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/BUILD",
    ]
    for bfile in targets:
        if not bfile.exists():
            continue
        text = bfile.read_text(encoding="utf-8")
        if '"-warnings-as-errors"' in text:
            bfile.write_text(text.replace('"-warnings-as-errors",', ""), encoding="utf-8")
            print(f"[patch] Relaxed -warnings-as-errors in {bfile.relative_to(repo)}")


def copy_native_sources(repo: Path) -> None:
    core_dst = repo / "submodules/TelegramCore/Sources/UpGiwSkinStore.swift"
    ui_dst = repo / "submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/UpGiwSkinChangerScreen.swift"

    core_dst.parent.mkdir(parents=True, exist_ok=True)
    ui_dst.parent.mkdir(parents=True, exist_ok=True)

    shutil.copy2(PATCHES_DIR / "UpGiwSkinStore.swift", core_dst)
    shutil.copy2(PATCHES_DIR / "UpGiwSkinChangerScreen.swift", ui_dst)
    print(f"[patch] Installed {core_dst.relative_to(repo)}")
    print(f"[patch] Installed {ui_dst.relative_to(repo)}")


def patch_peer_info_header(repo: Path) -> None:
    header = repo / "submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/PeerInfoHeaderNode.swift"
    if not header.exists():
        print("[warn] PeerInfoHeaderNode.swift not found; skipping header patch.")
        return

    text = header.read_text(encoding="utf-8")
    if "UpGiwSkinStore.shared.profile" in text:
        print("[patch] PeerInfoHeaderNode.swift already patched.")
        return

    # 1) Override title (display name + Major/Verified badges) for own profile / settings
    title_anchor = "titleStringText = title"
    title_patch = """let upgiwSkin = (peer.id == self.context.account.peerId && (self.isMyProfile || self.isSettings))
                ? UpGiwSkinStore.shared.profile(for: peer.id.toInt64())
                : nil
            if let skin = upgiwSkin, skin.enabled {
                if !skin.customName.isEmpty {
                    title = skin.customName
                }
                if skin.majorVerified {
                    title += " ★"
                }
            }
            titleStringText = title"""
    if title_anchor in text:
        text = text.replace(title_anchor, title_patch, 1)
        print("[patch] Patched title & Major badge in PeerInfoHeaderNode.swift")

    # 2) Override phone number (+888) and username in Settings header
    phone_anchor = "var subtitle = formatPhoneNumber(context: self.context, number: user.phone ?? \"\")"
    phone_patch = """var subtitle = formatPhoneNumber(context: self.context, number: user.phone ?? "")
                if let skin = upgiwSkin, skin.enabled, !skin.customPhone.isEmpty {
                    subtitle = skin.customPhone
                }"""
    if phone_anchor in text:
        text = text.replace(phone_anchor, phone_patch, 1)
        print("[patch] Patched +888 phone in Settings header (PeerInfoHeaderNode.swift)")

    # 3) Show +888 + Major status + gifts summary in My Profile header
    online_anchor = "subtitleStringText = presentationData.strings.Presence_online"
    online_patch = """if let skin = upgiwSkin, skin.enabled {
                    var parts: [String] = []
                    if !skin.customPhone.isEmpty { parts.append(skin.customPhone) }
                    if skin.majorVerified && !skin.majorRank.isEmpty { parts.append(skin.majorRank) }
                    if !skin.gifts.isEmpty { parts.append("🎁 \\(skin.gifts.count)") }
                    subtitleStringText = parts.isEmpty ? presentationData.strings.Presence_online : parts.joined(separator: " · ")
                } else {
                    subtitleStringText = presentationData.strings.Presence_online
                }"""
    if online_anchor in text:
        text = text.replace(online_anchor, online_patch, 1)
        print("[patch] Patched My Profile subtitle in PeerInfoHeaderNode.swift")

    header.write_text(text, encoding="utf-8")


def patch_peer_info_screen_button(repo: Path) -> None:
    """Adds a native '💎 Скинченджер' button at the very bottom of the Profile/Settings screen."""
    screen = repo / "submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/PeerInfoScreen.swift"
    if not screen.exists():
        # Search fallback if file moved
        matches = list((repo / "submodules/TelegramUI/Components/PeerInfo").rglob("PeerInfoScreen.swift"))
        if not matches:
            print("[warn] PeerInfoScreen.swift not found; skipping bottom profile button patch.")
            return
        screen = matches[0]

    text = screen.read_text(encoding="utf-8")
    if "UpGiwSkinChangerViewController" in text:
        print("[patch] PeerInfoScreen.swift already patched.")
        return

    # Inject a native footer button into PeerInfoScreenImpl when isSettings or isMyProfile
    helper_ext = """

// MARK: - UpGiw Native SkinChanger Button (Bottom of Profile/Settings)
private var upgiwButtonAssocKey: UInt8 = 0

private extension PeerInfoScreenImpl {
    func upgiwEnsureBottomProfileButton() {
        guard self.isSettings || self.peerId == self.context.account.peerId else {
            return
        }
        if objc_getAssociatedObject(self, &upgiwButtonAssocKey) != nil {
            return
        }
        let btn = UIButton(type: .system)
        btn.setTitle("💎 Скинченджер", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 15.0, weight: .semibold)
        btn.backgroundColor = UIColor(red: 0.14, green: 0.48, blue: 0.96, alpha: 0.96)
        btn.layer.cornerRadius = 21.0
        btn.layer.borderWidth = 1.0
        btn.layer.borderColor = UIColor(white: 1.0, alpha: 0.25).cgColor
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.addTarget(self, action: #selector(self.upgiwOpenSkinChanger), for: .touchUpInside)

        self.view.addSubview(btn)
        NSLayoutConstraint.activate([
            btn.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            btn.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor, constant: -16.0),
            btn.heightAnchor.constraint(equalToConstant: 42.0),
            btn.widthAnchor.constraint(greaterThanOrEqualToConstant: 184.0)
        ])
        objc_setAssociatedObject(self, &upgiwButtonAssocKey, btn, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    @objc func upgiwOpenSkinChanger() {
        let vc = UpGiwSkinChangerViewController(accountId: self.context.account.peerId.toInt64())
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .pageSheet
        self.present(nav, animated: true)
    }
}
"""
    # Hook viewDidAppear in PeerInfoScreenImpl
    vda_pattern = re.compile(r"(override\s+(?:public\s+)?func\s+viewDidAppear\(_\s+animated:\s+Bool\)\s*\{)")
    if vda_pattern.search(text):
        text = vda_pattern.sub(r"\1\n        self.upgiwEnsureBottomProfileButton()", text, count=1)
        text = text + helper_ext
        screen.write_text(text, encoding="utf-8")
        print(f"[patch] Added native bottom Profile button in {screen.relative_to(repo)}")
    else:
        print("[warn] Could not locate viewDidAppear in PeerInfoScreen.swift")


def main() -> None:
    if len(sys.argv) < 2:
        print("Usage: python3 apply_patches.py <path-to-Telegram-iOS>")
        sys.exit(1)

    repo = Path(sys.argv[1]).resolve()
    if not repo.exists():
        print(f"Error: Telegram-iOS path does not exist: {repo}")
        sys.exit(1)

    relax_warnings_as_errors(repo)
    copy_native_sources(repo)
    patch_peer_info_header(repo)
    patch_peer_info_screen_button(repo)
    print("[patch] All native UpGiw SkinChanger patches applied successfully!")


if __name__ == "__main__":
    main()
