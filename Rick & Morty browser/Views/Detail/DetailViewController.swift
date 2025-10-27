//
//  DetailViewController.swift
//  Rick & Morty Browser
//
//  Created by Анатолий Чириков on 22.09.2025.
//

import UIKit
import SnapKit
import Nuke
import AVFoundation


final class DetailViewController: UIViewController {
    
    //MARK: - Favorite
    private let favoriteStore: FavoriteStoring = CoreDataFavoriteStore.shared
    private var isFav = false
    private var favButton: UIBarButtonItem!
    
    //MARK: - Morty voice
    private let hintView = MortyHintView()
    private var lastHintTime: Date?
    private let mortyVoice = MortyVoicePlayer(resource: "morty_hint", ext: "caf")
    
    //MARK: - Audio SFX
    private var sfxCharge: AVAudioPlayer?
    private var sfxOpen: AVAudioPlayer?
    private var sfxAbort: AVAudioPlayer?
    
    //MARK: - Charge
    private var isCharging = false
    private var chargeLink: CADisplayLink?
    private var chargeStartTime: CFTimeInterval = 0
    private var chargeDuration: CFTimeInterval = 1.6
    private var chargeProgress: CGFloat = 0
    private let chargeGradient = CAGradientLayer()
    private let chargeLayer = CAShapeLayer()
    
    //MARK: - Haptic
    private var milestoneIndex = 0
    private let milestones: [CGFloat] = [0.25, 0.5, 0.75]
    private let hapticImpact = UIImpactFeedbackGenerator(style: .soft)
    private let hapcticNotify = UINotificationFeedbackGenerator()
    
    //MARK: - Portal particles
    private var portalEmitter: CAEmitterLayer?
    
    //MARK: - Portal transition
    private var portalTransitionCenter: CGPoint?
    private var resetNavDelegateONNextDidShow = false
    
    // MARK: Properties
    private var detailItems: DetailRMViewModel
    private var imageTask: ImageTask?
    

    // MARK: UI
    private let scrollView = UIScrollView()
    private let content = UIStackView()

    // Header
    private let headerContainer = UIView()
    private let portalRing = PortalRingView()
    private let avatarImageView = UIImageView()
    private let statusPill = StatusPillView()
    private let nameLabel = UILabel()

    // Cards
    private let infoCard = GlassCardView()

    // Actions
    private let portalButton = NeonButton(type: .system)
    private let shareButton = UIButton(type: .system)

    // Background layers
    private let gradientBG = CAGradientLayer()
    private let glow1 = UIView()
    private let glow2 = UIView()

    // MARK: Init
    init(detailItems: DetailRMViewModel) {
        self.detailItems = detailItems
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    // MARK: Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        configureBackground()
        setupUI()
        setupAudio()
        apply(detailItems)
        setupFavoritesUI()
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(handleFavoritesChanged(_:)),
                                               name: .favoriteChanged,
                                               object: nil)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientBG.frame = view.bounds
        glow1.layer.cornerRadius = glow1.bounds.width/2
        glow2.layer.cornerRadius = glow2.bounds.width/2
    }

    deinit {
        imageTask?.cancel()
        chargeLink?.invalidate()
        sfxCharge?.stop()
        mortyVoice.stop()
    }

    // MARK: Setup
    private func configureBackground() {
        view.layer.insertSublayer(gradientBG, at: 0)
        gradientBG.colors = [RMTheme.bg1.cgColor, RMTheme.bg2.cgColor]
        gradientBG.startPoint = CGPoint(x: 0.1, y: 0.0)
        gradientBG.endPoint = CGPoint(x: 0.9, y: 1.0)

        glow1.backgroundColor = RMTheme.plasmaPurple.withAlphaComponent(0.18)
        glow2.backgroundColor = RMTheme.portal2.withAlphaComponent(0.14)

        view.addSubview(glow1)
        view.addSubview(glow2)

        // big blurred color blobs
        glow1.snp.makeConstraints { make in
            make.width.height.equalTo(420)
            make.centerX.equalToSuperview().offset(-160)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(-140)
        }
        glow1.layer.shadowColor = RMTheme.plasmaPurple.cgColor
        glow1.layer.shadowRadius = 80
        glow1.layer.shadowOpacity = 0.9
        glow1.layer.shadowOffset = .zero

        glow2.snp.makeConstraints { make in
            make.width.height.equalTo(360)
            make.centerX.equalToSuperview().offset(140)
            make.bottom.equalToSuperview().inset(-140)
        }
        glow2.layer.shadowColor = RMTheme.portal2.cgColor
        glow2.layer.shadowRadius = 70
        glow2.layer.shadowOpacity = 0.9
        glow2.layer.shadowOffset = .zero

        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
    }

    private func setupUI() {
        view.addSubview(scrollView)
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false

        scrollView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }

        scrollView.addSubview(content)
        content.axis = .vertical
        content.spacing = 20
        content.alignment = .fill
        content.distribution = .fill
        content.layoutMargins = UIEdgeInsets(top: 16, left: 20, bottom: 40, right: 20)
        content.isLayoutMarginsRelativeArrangement = true

        content.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(scrollView.snp.width)
        }

        // Header block
        content.addArrangedSubview(headerContainer)
        headerContainer.snp.makeConstraints { $0.height.greaterThanOrEqualTo(260) }

        headerContainer.addSubview(portalRing)
        portalRing.lineWidth = 8
        portalRing.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview()
            make.height.width.equalTo(220)
        }

        headerContainer.addSubview(avatarImageView)
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.layer.cornerRadius = 100
        avatarImageView.layer.masksToBounds = true
        avatarImageView.layer.borderWidth = 1
        avatarImageView.layer.borderColor = UIColor.white.withAlphaComponent(0.15).cgColor
        avatarImageView.snp.makeConstraints { make in
            make.centerX.equalTo(portalRing)
            make.centerY.equalTo(portalRing)
            make.height.width.equalTo(200)
        }

        headerContainer.addSubview(statusPill)
        statusPill.snp.makeConstraints { make in
            make.centerX.equalTo(avatarImageView.snp.trailing).offset(-20)
            make.centerY.equalTo(avatarImageView.snp.top).offset(20)
            make.height.equalTo(32)
        }

        headerContainer.addSubview(nameLabel)
        nameLabel.textAlignment = .center
        nameLabel.font = .systemFont(ofSize: 30, weight: .heavy)
        nameLabel.textColor = .white
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.85
        nameLabel.snp.makeConstraints { make in
            make.top.equalTo(avatarImageView.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(12)
            make.bottom.equalToSuperview()
        }

        // Info card (glass)
        content.addArrangedSubview(infoCard)
        let row1 = infoRow(icon: "sparkles", title: L10n.detailSpecies)
        let row2 = infoRow(icon: "figure", title: L10n.detailGender)
        infoCard.contentStack.addArrangedSubview(row1)
        infoCard.contentStack.addArrangedSubview(divider())
        infoCard.contentStack.addArrangedSubview(row2)

        // Actions
        let actions = UIStackView(arrangedSubviews: [portalButton, shareButton])
        actions.axis = .horizontal
        actions.spacing = 12
        actions.distribution = .fillProportionally
        content.addArrangedSubview(actions)
        
        let longPress = UILongPressGestureRecognizer(target: self,
                                                     action: #selector(openPortalTapped(_:)))
        longPress.minimumPressDuration = 0.20
        longPress.cancelsTouchesInView = true

        portalButton.setTitle(L10n.detailOpenPortal, for: .normal)
        portalButton.addGestureRecognizer(longPress)
        portalButton.addTarget(self, action: #selector(showPortalHint), for: .touchUpInside)

        shareButton.setTitle(L10n.detailShare, for: .normal)
        shareButton.setTitleColor(.white, for: .normal)
        shareButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        shareButton.layer.cornerRadius = 22
        shareButton.layer.masksToBounds = true
        shareButton.backgroundColor = RMTheme.plasmaPurple
        shareButton.contentEdgeInsets = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16)
        shareButton.addTarget(self, action: #selector(shareTapped), for: .touchUpInside)
    }
    
    private func setupFavoritesUI(/*store: FavoriteStoring*/) {
        isFav = favoriteStore.isFavorite(id: detailItems.id)
        favButton = UIBarButtonItem(image: UIImage(systemName: isFav ? "heart.fill" : "heart"),
                                    style: .plain,
                                    target: self,
                                    action: #selector(toggleFavorite))
        favButton.tintColor = isFav ? RMTheme.portal2 : .white
        navigationItem.rightBarButtonItems = [favButton] + (navigationItem.rightBarButtonItems ?? [])
    }

    private func infoRow(icon: String, title: String) -> UIStackView {
        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = RMTheme.portal2
        iconView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        titleLabel.font = .systemFont(ofSize: 14, weight: .regular)

        let valueLabel = UILabel()
        valueLabel.tag = 101 // для дальнейшего поиска
        valueLabel.textColor = .white
        valueLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        valueLabel.textAlignment = .right
        valueLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        let row = UIStackView(arrangedSubviews: [iconView, titleLabel, UIView(), valueLabel])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 10
        iconView.snp.makeConstraints { $0.width.height.equalTo(18) }
        return row
    }

    private func divider() -> UIView {
        let v = UIView()
        v.backgroundColor = UIColor.white.withAlphaComponent(0.12)
        v.snp.makeConstraints { $0.height.equalTo(1) }
        return v
    }

    // MARK: - Apply VM
    private func apply(_ vm: DetailRMViewModel) {
        title = vm.name

        nameLabel.text = vm.name
        statusPill.apply(status: vm.status)

        // Fill card rows
        if let r1 = infoCard.contentStack.arrangedSubviews.compactMap({ $0 as? UIStackView }).first,
           let value = r1.arrangedSubviews.last as? UILabel {
            value.text = vm.species
        }
        if let r2 = infoCard.contentStack.arrangedSubviews.compactMap({ $0 as? UIStackView }).dropFirst().first,
           let value = r2.arrangedSubviews.last as? UILabel {
            value.text = vm.gender
        }

        // Load image
        imageTask?.cancel()
        let request = ImageRequest(url: vm.image)
        imageTask = ImagePipeline.shared.loadImage(with: request) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let response):
                self.avatarImageView.image = response.image
            case .failure:
                self.avatarImageView.image = UIImage(systemName: "person.crop.circle.badge.xmark")
                self.avatarImageView.tintColor = .secondaryLabel
            }
        }
    }

    // MARK: - Actions
    @objc private func toggleFavorite() {
        isFav.toggle()
        favButton.image = UIImage(systemName: isFav ? "heart.fill" : "heart")
        favButton.tintColor = isFav ? RMTheme.portal2 : .white
        
        let gen = UIImpactFeedbackGenerator(style: .light); gen.impactOccurred()

        
        if isFav {
            favoriteStore.addFavorite(detailItems)
        } else {
            favoriteStore.removeFavorite(id: detailItems.id)
        }
        
    }
    
    @objc private func handleFavoritesChanged(_ note: Notification) {
        isFav = favoriteStore.isFavorite(id: detailItems.id)
        favButton.image = UIImage(systemName: isFav ? "heart.fill" : "heart")
        favButton.tintColor = isFav ? RMTheme.portal2 : .white
    }
    
    @objc private func showPortalHint() {
        //не мешаем зарядке
        guard !isCharging else { return }
        //троттлинг
        if let t = lastHintTime, Date().timeIntervalSince(t) < 1.2 { return }
        lastHintTime = Date()
        
        let text = "Эй, дружище, удерживай кнопку чтобы открыть портал"
        hintView.show(over: view, anchoredTo: portalButton, text: text, autoDismiss: 2.0)
        mortyVoice.playOnce()
    }
    
    @objc private func openPortalTapped(_ gesture: UILongPressGestureRecognizer) {
        switch gesture.state {
        case .began:
            guard !isCharging else { return }
            isCharging = true
            beinCharge()
        case .ended, .cancelled, .failed:
            if isCharging && chargeProgress < 1 {
                isCharging = false
                abortCharge()
            } else {
                isCharging = false
            }
         default:
            break
        }
        
        /*
        // Пример простой анимации «пульса» портала
        let pulse = CASpringAnimation(keyPath: "transform.scale")
        pulse.fromValue = 1.0
        pulse.toValue = 1.08
        pulse.stiffness = 120
        pulse.mass = 0.6
        pulse.damping = 10
        pulse.duration = 0.6
        portalRing.layer.add(pulse, forKey: "pulse")
        

        let haptic = UIImpactFeedbackGenerator(style: .soft)
        haptic.impactOccurred()*/
    }

    @objc private func shareTapped() {
        
        let url = detailItems.image
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            guard let data = data, error == nil else { return }
            
            let fileName = "rick-\(UUID().uuidString).jpg"
            let fileUrl = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
            
            do {
                try data.write(to: fileUrl)
                
                DispatchQueue.main.async {
                    let items: [Any] = [fileUrl]
                    let vc = UIActivityViewController(activityItems: items, applicationActivities: nil)
                    
                    if let popover = vc.popoverPresentationController {
                        popover.sourceView = self.view
                        popover.sourceRect = self.view.bounds
                    }
                    self.present(vc, animated: true)
                }
            } catch {
                print("Ошибка записи файла: \(error)")
            }
        }.resume()
    }
    
    
    //MARK: - Began, ended, cancelled, failed
    private func beinCharge() {
        startChargeSound()
        //подготовка хаптик
        hapticImpact.prepare()
        hapcticNotify.prepare()
        
        //сброс состояний
        chargeProgress = 0
        milestoneIndex = 0
        chargeStartTime = CACurrentMediaTime()
        
        //визул кольца прогресса
        installChargeRing()
        
        //небольшой "вдох" портала
        UIView.animate(withDuration: 0.18) {
            self.portalButton.transform = CGAffineTransform(scaleX: 0.98, y: 0.98)
            self.portalRing.transform = CGAffineTransform(scaleX: 1.03, y: 1.03)
        }
        
        //запуск тикера
        chargeLink?.invalidate()
        chargeLink = CADisplayLink(target: self, selector: #selector(tickCharge))
        chargeLink?.add(to: .main, forMode: .common)
    }
    
    @objc private func tickCharge() {
        guard isCharging else {
            chargeLink?.invalidate()
            chargeLink = nil
            return
        }
        let now = CACurrentMediaTime()
        let elapsed = now - chargeStartTime
        let p = min(max(elapsed / chargeDuration, 0), 1)
        chargeProgress = CGFloat(p)
        
        //обновляем визуал
        chargeLayer.strokeEnd = chargeProgress
        chargeLayer.shadowOpacity = Float(0.2 + 0.6 * chargeProgress)
        chargeLayer.lineWidth = 8 - 4 * chargeProgress
        portalRing.transform = CGAffineTransform(scaleX: 1.03 + 0.02 * chargeProgress,
                                                 y: 1.03 + 0.02 * chargeProgress)
        
        //микро-хаптики
        if milestoneIndex < milestones.count, chargeProgress >= milestones[milestoneIndex] {
            hapticImpact.impactOccurred(intensity: 0.7)
            milestoneIndex += 1
        }
        
        if chargeProgress >= 1 {
            isCharging = false
            finishChargeSuccess()
        }
    }
    
    private func finishChargeSuccess() {
        chargeLink?.invalidate()
        chargeLink = nil
        
        stopChargeSound(fade: 0.12) { [weak self] in
            self?.playOpenSound()
        }
        
        //вспышка и выстрел
        hapcticNotify.notificationOccurred(.success)
        spawnPortalParticles()
        UIView.animate(withDuration: 0.12, animations: {
            self.portalButton.transform = CGAffineTransform(scaleX: 1.06, y: 1.06)
            self.portalRing.transform = CGAffineTransform(scaleX: 1.08, y: 1.08)
            self.chargeGradient.opacity = 1
        }) { _ in
            UIView.animate(withDuration: 0.18) {
                self.portalButton.transform = .identity
                self.portalRing.transform = .identity
            }
        }
        
        //короткое затухание кольца и очистка
        CATransaction.begin()
        CATransaction.setAnimationDuration(0.2)
        chargeGradient.opacity = 0
        CATransaction.setCompletionBlock { [weak self] in
            self?.removeChargeRing()
            self?.startPortalTransition()
        }
        CATransaction.commit()
    }
    
    private func abortCharge() {
        chargeLink?.invalidate()
        chargeLink = nil
        
        stopChargeSound(fade: 0.08)
        playAbortSound()
        
        hapcticNotify.notificationOccurred(.warning)
        
        //Откат
        UIView.animate(withDuration: 0.18) {
            self.portalRing.transform = .identity
            self.portalButton.transform = .identity
        }
        
        //сводим прогресс к нулю
        let current = (chargeLayer.presentation()?.strokeEnd as NSNumber?)?.doubleValue ?? Double(chargeLayer.strokeEnd)
        let anim = CABasicAnimation(keyPath: "strokeEnd")
        anim.fromValue = current
        anim.toValue = 0
        anim.duration = 0.18
        chargeLayer.strokeEnd = 0
        chargeLayer.add(anim, forKey: "abort")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.removeChargeRing()
        }
    }
    
    private func installChargeRing() {
        //Градиент
        chargeGradient.colors = [RMTheme.portal1.cgColor, RMTheme.portal2.cgColor, RMTheme.portal3.cgColor]
        chargeGradient.startPoint = CGPoint(x: 0, y: 0)
        chargeGradient.endPoint = CGPoint(x: 1, y: 1)
        chargeGradient.opacity = 0.9
        
        //Маска
        chargeLayer.fillColor = UIColor.clear.cgColor
        chargeLayer.strokeColor = UIColor.white.cgColor
        chargeLayer.lineCap = .round
        chargeLayer.lineWidth = 8
        chargeLayer.strokeStart = 0
        chargeLayer.strokeEnd = 0
        
        //Glow
        chargeLayer.shadowColor = RMTheme.portal2.cgColor
        chargeLayer.shadowOpacity = 0.2
        chargeLayer.shadowRadius = 10
        
        //фреймы слоев
        chargeGradient.frame = headerContainer.bounds
        chargeLayer.frame = headerContainer.bounds
        
        //круг совпадает с PortalRing
        let ringRect = portalRing.frame.insetBy(dx: 6, dy: 6)
        chargeLayer.path = UIBezierPath(ovalIn: ringRect).cgPath
        
        chargeGradient.mask = chargeLayer
        headerContainer.layer.addSublayer(chargeGradient)
    }
    
    private func removeChargeRing() {
        chargeGradient.mask = nil
        chargeGradient.removeFromSuperlayer()
    }
    
    //MARK: - Setup Audio
    
    private func setupAudio() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient,
                                 mode: .default,
                                 options: [.mixWithOthers])
        try? session.setActive(true)
        
        sfxCharge = makePlayer(name: "portal_charge", ext: "caf", loops: -1, volume: 0.35)
        sfxOpen = makePlayer(name: "portal_open", ext: "caf", loops: 0, volume: 0.9)
        sfxAbort = makePlayer(name: "portal_abort", ext: "caf", loops: 0, volume: 0.5)
    }
    
    private func makePlayer(name: String, ext: String, loops: Int, volume: Float) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: name, withExtension: ext) else {
            print("Audio file not found:", name, ext)
            return nil
        }
        do {
            let p = try AVAudioPlayer(contentsOf: url)
            p.numberOfLoops = loops
            p.volume = volume
            p.prepareToPlay()
            return p
        } catch {
            print( "Audio load error", error)
            return nil
        }
    }
    
    private func startChargeSound() {
        guard let p = sfxCharge else { return }
        if !p.isPlaying {
            p.volume = 0.0
            p.currentTime = 0
            p.play()
            p.setVolume(0.35, fadeDuration: 0.08)
        }
    }
    
    private func stopChargeSound(fade duration: TimeInterval = 0.12,
                                 completion: (() -> Void)? = nil) {
        guard let p = sfxCharge, p.isPlaying else {
            completion?()
            return }
        p.setVolume(0.0, fadeDuration: duration)
        DispatchQueue.main.asyncAfter(deadline: .now() + duration + 0.02) {
            p.stop()
            p.volume = 0.35
            completion?()
        }
        
    }
    
    private func playOpenSound() {
        sfxOpen?.currentTime = 0
        sfxOpen?.play()
    }
    
    private func playAbortSound() {
        sfxAbort?.currentTime = 0
        sfxAbort?.play()
    }
    
    //MARK: - methods Portal particles
    
    private func spawnPortalParticles() {
        let ringFrame = headerContainer.convert(portalRing.frame, to: headerContainer)
        let center = CGPoint(x: ringFrame.midX, y: ringFrame.midY)
        let radius = max(ringFrame.width, ringFrame.height) * 0.5
        
        let emitter = CAEmitterLayer()
        emitter.emitterPosition = center
        emitter.emitterShape = .circle
        emitter.emitterSize = CGSize(width: radius, height: radius)
        emitter.emitterMode = .outline
        emitter.birthRate = 1
        
        let colors: [UIColor] = [RMTheme.portal1, RMTheme.portal2, RMTheme.acidYellow]
        var cells: [CAEmitterCell] = []
        
        for c in colors {
            let cell = CAEmitterCell()
            cell.contents = makeParticleImage(color: c).cgImage
            cell.birthRate = 180
            cell.lifetime = 0.7
            cell.lifetimeRange = 0.25
            cell.velocity = 120
            cell.velocityRange = 50
            cell.emissionRange = .pi * 2
            cell.scale = 0.06
            cell.scaleRange = 0.04
            cell.alphaSpeed = -1.2
            cell.spin = 2
            cell.spinRange = 5
            cells.append(cell)
        }
        emitter.emitterCells = cells
        headerContainer.layer.addSublayer(emitter)
        portalEmitter = emitter
        
        //короткий всплеск и удаление
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak emitter] in
            emitter?.birthRate = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak emitter] in
            emitter?.removeFromSuperlayer()
        }
    }
    
    
    private func makeParticleImage(color: UIColor) -> UIImage {
        let size = CGSize(width: 20, height: 20)
        let rect = CGRect(origin: .zero, size: size)
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        let ctx = UIGraphicsGetCurrentContext()
        ctx?.setFillColor(color.cgColor)
        UIBezierPath(ovalIn: rect).fill()
        let img = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        return img
    }
    
    //MARK: - methods portal transition
    private func startPortalTransition() {
        guard let nav = navigationController else { return }
        
        //центр портала в координатах nav.view
        let centerInNav = portalRing.superview?.convert(portalRing.center, to: nav.view) ?? nav.view.center
        portalTransitionCenter = centerInNav
        
        let vc = EpisodeViewController(
            characterName: detailItems.name,
            avatar: detailItems.image,
            episodeIDs: detailItems.episodesIDs,
            service: RMCharacterService())
        nav.delegate = self
        resetNavDelegateONNextDidShow = true
        nav.pushViewController(vc, animated: true)
    }
}
//MARK: - navVCDelegate
extension DetailViewController: UINavigationControllerDelegate {
    func navigationController(_ navigationController: UINavigationController,
                              animationControllerFor operation: UINavigationController.Operation,
                              from fromVC: UIViewController,
                              to toVC: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
        guard operation == .push, fromVC === self, let center = portalTransitionCenter else { return nil }
        return CircularPortalPushAnimator(center: center)
    }
    func navigationController(_ navigationController: UINavigationController,
                              didShow viewController: UIViewController,
                              animated: Bool) {
        if resetNavDelegateONNextDidShow, viewController is EpisodeViewController {
            navigationController.delegate = nil
            resetNavDelegateONNextDidShow = false
        }
    }
}
