import Foundation
import UIKit
import TelegramCore

public final class UpGiwSkinChangerViewController: UITableViewController {
    private let accountId: Int64
    private var profile: UpGiwSkinProfile
    private var selectedCraftIds: Set<String> = []

    private enum Section: Int, CaseIterable {
        case status = 0
        case profile = 1
        case verification = 2
        case cardStyle = 3
        case gifts = 4
    }

    public init(accountId: Int64) {
        self.accountId = accountId
        self.profile = UpGiwSkinStore.shared.profile(for: accountId)
        super.init(style: .insetGrouped)
        self.title = "💎 Скинченджер"
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = UIColor(red: 0.06, green: 0.08, blue: 0.12, alpha: 1.0)
        self.tableView.backgroundColor = UIColor(red: 0.06, green: 0.08, blue: 0.12, alpha: 1.0)
        self.tableView.separatorColor = UIColor(white: 1.0, alpha: 0.08)
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .done,
            target: self,
            action: #selector(self.closeTapped)
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.storeChanged),
            name: UpGiwSkinStore.didChangeNotification,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func closeTapped() {
        if let nav = self.navigationController, nav.viewControllers.count > 1 {
            nav.popViewController(animated: true)
        } else {
            self.dismiss(animated: true)
        }
    }

    @objc private func storeChanged() {
        self.profile = UpGiwSkinStore.shared.profile(for: self.accountId)
        self.tableView.reloadData()
    }

    public override func numberOfSections(in tableView: UITableView) -> Int {
        return Section.allCases.count
    }

    public override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch Section(rawValue: section) {
        case .status: return "Режим скинченджера"
        case .profile: return "Профиль и номер +888"
        case .verification: return "Верификация Major и статусы"
        case .cardStyle: return "Оформление профиля и Gram-карточки"
        case .gifts: return "Подарки, крафт и копирование (\(self.profile.gifts.count))"
        case .none: return nil
        }
    }

    public override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch Section(rawValue: section) {
        case .status: return 1
        case .profile: return 4
        case .verification: return 4
        case .cardStyle: return 2
        case .gifts: return 3 + self.profile.gifts.count
        case .none: return 0
        }
    }

    public override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .value1, reuseIdentifier: nil)
        cell.backgroundColor = UIColor(red: 0.10, green: 0.13, blue: 0.19, alpha: 1.0)
        cell.textLabel?.textColor = .white
        cell.detailTextLabel?.textColor = UIColor(red: 0.56, green: 0.65, blue: 0.78, alpha: 1.0)
        cell.selectionStyle = .default

        switch Section(rawValue: indexPath.section) {
        case .status:
            cell.textLabel?.text = "Включить Скинченджер"
            cell.accessoryView = self.makeSwitch(isOn: self.profile.enabled, tag: 100)
            cell.selectionStyle = .none

        case .profile:
            switch indexPath.row {
            case 0:
                cell.textLabel?.text = "Номер (+888)"
                cell.detailTextLabel?.text = self.profile.customPhone.isEmpty ? "Не задан" : self.profile.customPhone
                cell.accessoryType = .disclosureIndicator
            case 1:
                cell.textLabel?.text = "🎲 Сгенерировать случайный +888"
                cell.textLabel?.textColor = UIColor(red: 0.25, green: 0.66, blue: 1.0, alpha: 1.0)
            case 2:
                cell.textLabel?.text = "Имя в профиле"
                cell.detailTextLabel?.text = self.profile.customName.isEmpty ? "Из Telegram" : self.profile.customName
                cell.accessoryType = .disclosureIndicator
            default:
                cell.textLabel?.text = "@username"
                cell.detailTextLabel?.text = self.profile.customUsername.isEmpty ? "Из Telegram" : self.profile.customUsername
                cell.accessoryType = .disclosureIndicator
            }

        case .verification:
            switch indexPath.row {
            case 0:
                cell.textLabel?.text = "Верификация Major ★"
                cell.accessoryView = self.makeSwitch(isOn: self.profile.majorVerified, tag: 200)
                cell.selectionStyle = .none
            case 1:
                cell.textLabel?.text = "Подпись Major"
                cell.detailTextLabel?.text = self.profile.majorRank
                cell.accessoryType = .disclosureIndicator
            case 2:
                cell.textLabel?.text = "Telegram Verified ✓"
                cell.accessoryView = self.makeSwitch(isOn: self.profile.telegramVerified, tag: 201)
                cell.selectionStyle = .none
            default:
                cell.textLabel?.text = "Telegram Premium ✦"
                cell.accessoryView = self.makeSwitch(isOn: self.profile.telegramPremium, tag: 202)
                cell.selectionStyle = .none
            }

        case .cardStyle:
            if indexPath.row == 0 {
                cell.textLabel?.text = "Фон / скин карточки"
                cell.detailTextLabel?.text = self.profile.cardBackdropName
                cell.accessoryType = .disclosureIndicator
            } else {
                cell.textLabel?.text = "Узор карточки"
                cell.detailTextLabel?.text = self.profile.cardPatternName
                cell.accessoryType = .disclosureIndicator
            }

        case .gifts:
            if indexPath.row == 0 {
                cell.textLabel?.text = "➕ Создать подарок (Модель / Фон / Узор)"
                cell.textLabel?.textColor = UIColor(red: 0.25, green: 0.66, blue: 1.0, alpha: 1.0)
            } else if indexPath.row == 1 {
                cell.textLabel?.text = "📋 Скопировать подарок по ссылке t.me/nft/..."
                cell.textLabel?.textColor = UIColor(red: 0.35, green: 0.85, blue: 0.62, alpha: 1.0)
            } else if indexPath.row == 2 {
                cell.textLabel?.text = "⚒️ Скрафтить выбранные (\(self.selectedCraftIds.count)/2)"
                cell.textLabel?.textColor = self.selectedCraftIds.count == 2
                    ? UIColor(red: 0.97, green: 0.79, blue: 0.28, alpha: 1.0)
                    : UIColor(white: 0.5, alpha: 1.0)
            } else {
                let gift = self.profile.gifts[indexPath.row - 3]
                let picked = self.selectedCraftIds.contains(gift.id)
                cell.textLabel?.text = "\(picked ? "✅ " : "🎁 ")\(gift.title) #\(gift.number)" + (gift.level > 1 ? " · Ур.\(gift.level)" : "")
                cell.detailTextLabel?.text = "\(gift.modelName) · \(gift.backdropName)"
            }

        case .none:
            break
        }
        return cell
    }

    public override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        switch Section(rawValue: indexPath.section) {
        case .profile:
            switch indexPath.row {
            case 0:
                self.promptText(title: "Номер +888", current: self.profile.customPhone, placeholder: "+888 0888 8888") { val in
                    UpGiwSkinStore.shared.update(for: self.accountId) { $0.customPhone = val }
                }
            case 1:
                let generated = UpGiwSkinStore.shared.generateRandom888Phone()
                UpGiwSkinStore.shared.update(for: self.accountId) { $0.customPhone = generated }
            case 2:
                self.promptText(title: "Имя профиля", current: self.profile.customName, placeholder: "Оставь пустым для родного имени") { val in
                    UpGiwSkinStore.shared.update(for: self.accountId) { $0.customName = val }
                }
            default:
                self.promptText(title: "Username", current: self.profile.customUsername, placeholder: "@username") { val in
                    UpGiwSkinStore.shared.update(for: self.accountId) { $0.customUsername = val }
                }
            }

        case .verification:
            if indexPath.row == 1 {
                self.promptText(title: "Статус Major", current: self.profile.majorRank, placeholder: "Major Verified ★") { val in
                    UpGiwSkinStore.shared.update(for: self.accountId) { $0.majorRank = val }
                }
            }

        case .cardStyle:
            if indexPath.row == 0 {
                self.pickOption(title: "Выбери фон / скин", options: UpGiwSkinStore.backdrops.map(\.name)) { idx in
                    let bg = UpGiwSkinStore.backdrops[idx]
                    UpGiwSkinStore.shared.update(for: self.accountId) {
                        $0.cardBackdropName = bg.name
                        $0.cardColorHex = bg.center
                    }
                }
            } else {
                self.pickOption(title: "Выбери узор", options: UpGiwSkinStore.patterns) { idx in
                    UpGiwSkinStore.shared.update(for: self.accountId) {
                        $0.cardPatternName = UpGiwSkinStore.patterns[idx]
                    }
                }
            }

        case .gifts:
            if indexPath.row == 0 {
                self.startGiftCreator()
            } else if indexPath.row == 1 {
                self.promptText(title: "Ссылка на подарок", current: "", placeholder: "t.me/nft/PlushPepe-777") { link in
                    _ = UpGiwSkinStore.shared.cloneGiftFromLink(accountId: self.accountId, link: link)
                }
            } else if indexPath.row == 2 {
                if self.selectedCraftIds.count == 2 {
                    let ids = Array(self.selectedCraftIds)
                    self.selectedCraftIds.removeAll()
                    _ = UpGiwSkinStore.shared.craftGifts(accountId: self.accountId, firstId: ids[0], secondId: ids[1])
                }
            } else {
                let gift = self.profile.gifts[indexPath.row - 3]
                if self.selectedCraftIds.contains(gift.id) {
                    self.selectedCraftIds.remove(gift.id)
                } else if self.selectedCraftIds.count < 2 {
                    self.selectedCraftIds.insert(gift.id)
                }
                self.tableView.reloadSections(IndexSet(integer: Section.gifts.rawValue), with: .none)
            }

        default:
            break
        }
    }

    public override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return indexPath.section == Section.gifts.rawValue && indexPath.row >= 3
    }

    public override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete && indexPath.section == Section.gifts.rawValue && indexPath.row >= 3 {
            let gift = self.profile.gifts[indexPath.row - 3]
            self.selectedCraftIds.remove(gift.id)
            UpGiwSkinStore.shared.update(for: self.accountId) {
                $0.gifts.removeAll { $0.id == gift.id }
            }
        }
    }

    private func makeSwitch(isOn: Bool, tag: Int) -> UISwitch {
        let sw = UISwitch()
        sw.isOn = isOn
        sw.tag = tag
        sw.addTarget(self, action: #selector(self.switchToggled(_:)), for: .valueChanged)
        return sw
    }

    @objc private func switchToggled(_ sender: UISwitch) {
        UpGiwSkinStore.shared.update(for: self.accountId) { p in
            switch sender.tag {
            case 100: p.enabled = sender.isOn
            case 200: p.majorVerified = sender.isOn
            case 201: p.telegramVerified = sender.isOn
            case 202: p.telegramPremium = sender.isOn
            default: break
            }
        }
    }

    private func startGiftCreator() {
        let collections = UpGiwSkinStore.giftModels.map(\.collection)
        self.pickOption(title: "1/3 · Коллекция", options: collections) { colIdx in
            let col = UpGiwSkinStore.giftModels[colIdx]
            self.pickOption(title: "2/3 · Модель (\(col.collection))", options: col.models) { modelIdx in
                let modelName = col.models[modelIdx]
                self.pickOption(title: "3/3 · Фон", options: UpGiwSkinStore.backdrops.map(\.name)) { bgIdx in
                    let bg = UpGiwSkinStore.backdrops[bgIdx]
                    let pat = UpGiwSkinStore.patterns.randomElement() ?? "Grenade"
                    let nextNum = (self.profile.gifts.map(\.number).max() ?? 0) + 1
                    let gift = UpGiwCustomGift(
                        title: col.collection,
                        slug: "\(col.collection.replacingOccurrences(of: " ", with: ""))-\(nextNum)",
                        number: nextNum,
                        modelName: modelName,
                        backdropName: bg.name,
                        patternName: pat,
                        centerColor: bg.center,
                        edgeColor: bg.edge,
                        patternColor: bg.pattern,
                        textColor: bg.text,
                        level: 1
                    )
                    UpGiwSkinStore.shared.update(for: self.accountId) { $0.gifts.insert(gift, at: 0) }
                }
            }
        }
    }

    private func promptText(title: String, current: String, placeholder: String, onSave: @escaping (String) -> Void) {
        let alert = UIAlertController(title: title, message: nil, preferredStyle: .alert)
        alert.addTextField { tf in
            tf.text = current
            tf.placeholder = placeholder
        }
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: "Сохранить", style: .default) { _ in
            onSave(alert.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "")
        })
        self.present(alert, animated: true)
    }

    private func pickOption(title: String, options: [String], onPick: @escaping (Int) -> Void) {
        let sheet = UIAlertController(title: title, message: nil, preferredStyle: .actionSheet)
        for (idx, option) in options.enumerated() {
            sheet.addAction(UIAlertAction(title: option, style: .default) { _ in onPick(idx) })
        }
        sheet.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        if let pop = sheet.popoverPresentationController {
            pop.sourceView = self.view
            pop.sourceRect = CGRect(x: self.view.bounds.midX, y: self.view.bounds.midY, width: 1, height: 1)
        }
        self.present(sheet, animated: true)
    }
}
