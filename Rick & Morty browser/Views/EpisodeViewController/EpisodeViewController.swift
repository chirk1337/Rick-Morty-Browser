//
//  EpisodeViewController.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 01.10.2025.
//

import UIKit
import SnapKit
import Nuke


final class EpisodeViewController: UIViewController {
    
    //MARK: - Input
    private let characterName: String
    private let avatarURL: URL?
    
    //MARK: - State
    private var episodes: [EpisodeVM] = []
    
    //MARK: - Background
    private let gradienBG = CAGradientLayer()
    private let glow1 = UIView()
    private let glow2 = UIView()
    
    //MARK: - UI
    private let scroll = UIScrollView()
    private let content = UIStackView()
    
    //MARK: - Header
    private let header = UIView()
    private let portalRing = PortalRingView()
    private let avatar = UIImageView()
    private let titleLabel = UILabel()
    
    //MARK: - Chips
    private let chipsScroll = UIScrollView()
    private let chipsStack = UIStackView()
    
    //MARK: - list
    private let listStack = UIStackView()
    
    //MARK: - properies
    private let episodeIDs: [Int]
    private let service: RMEpisodeServicing
    
    
    //MARK: - init
    init(characterName: String, avatar:URL?, episodeIDs: [Int], service: RMEpisodeServicing) {
        self.characterName = characterName
        self.avatarURL = avatar
        self.episodeIDs = episodeIDs
        self.service = service
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    //MARK: - life
    override func viewDidLoad() {
        super.viewDidLoad()
        configureBackground()
        setupUI()
        loadAvatar()
        fetchEpisodes()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradienBG.frame = view.bounds
        glow1.layer.cornerRadius = glow1.bounds.width/2
        glow2.layer.cornerRadius = glow2.bounds.width/2
    }
    
    //MARK: - ApplyVM
    func apply(_ items: [EpisodeVM]) {
        self.episodes = items
        renderList()
        renderChips()
    }
    
    //MARK: - Load Episodes
    private func fetchEpisodes() {
        service.fetchEpisodes(ids: episodeIDs) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let episodes):
                let sorted = episodes.sorted {$0.episode < $1.episode}
                let vms = sorted.map { EpisodeVM(id: $0.id, code: $0.episode, name: $0.name, airDate: $0.airDate)}
                DispatchQueue.main.async {
                    self.apply(vms)
                }
            case .failure(let error):
                print("Episode error: \(error)")
                DispatchQueue.main.async {
                    self.apply([])
                }
            }
        }
    }
    
    //MARK: - Private Methods
    private func configureBackground() {
        view.layer.insertSublayer(gradienBG, at: 0)
        gradienBG.colors = [RMTheme.bg1.cgColor, RMTheme.bg2.cgColor]
        gradienBG.startPoint = CGPoint(x: 0.1, y: 0.0)
        gradienBG.endPoint = CGPoint(x: 0.9, y: 1.0)
        
        glow1.backgroundColor = RMTheme.plasmaPurple.withAlphaComponent(0.18)
        glow2.backgroundColor = RMTheme.portal2.withAlphaComponent(0.14)
        view.addSubview(glow1)
        view.addSubview(glow2)
        
        glow1.snp.makeConstraints { make in
            make.width.height.equalTo(420)
            make.centerX.equalToSuperview().offset(-140)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(-120)
        }
        glow1.layer.shadowColor = RMTheme.plasmaPurple.cgColor
        glow1.layer.shadowRadius = 80
        glow1.layer.shadowOpacity = 0.9
        glow1.layer.shadowOffset = .zero
        
        glow2.snp.makeConstraints { make in
            make.width.height.equalTo(360)
            make.centerX.equalToSuperview().offset(140)
            make.bottom.equalToSuperview().inset(-120)
        }
        glow2.layer.shadowColor = RMTheme.portal2.cgColor
        glow2.layer.shadowRadius = 70
        glow2.layer.shadowOpacity = 0.9
        glow2.layer.shadowOffset = .zero
        
        navigationController?.navigationBar.tintColor = .white
        navigationItem.title = L10n.episodesTitle
    }
    
    private func setupUI() {
        view.addSubview(scroll)
        scroll.showsVerticalScrollIndicator = false
        scroll.alwaysBounceVertical = true
        scroll.snp.makeConstraints {
            $0.edges.equalTo(view.safeAreaLayoutGuide)
        }
        
        scroll.addSubview(content)
        content.axis = .vertical
        content.spacing = 20
        content.alignment = .fill
        content.distribution = .fill
        content.isLayoutMarginsRelativeArrangement = true
        content.layoutMargins = UIEdgeInsets(top: 16, left: 20, bottom: 40, right: 20)
        content.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(scroll.snp.width)
        }
        
        content.addArrangedSubview(header)
        header.snp.makeConstraints { $0.height.greaterThanOrEqualTo(240) }
        
        header.addSubview(portalRing)
        portalRing.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview()
            make.width.height.equalTo(180)
        }
        
        header.addSubview(avatar)
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 80
        avatar.layer.masksToBounds = true
        avatar.layer.borderWidth = 1
        avatar.layer.borderColor = UIColor.white.withAlphaComponent(0.15).cgColor
        avatar.snp.makeConstraints { make in
            make.centerX.equalTo(portalRing)
            make.centerY.equalTo(portalRing)
            make.width.height.equalTo(160)
        }
        
        header.addSubview(titleLabel)
        titleLabel.textAlignment = .center
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 24, weight: .heavy)
        titleLabel.text = "\(characterName)'s Episodes"
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(avatar.snp.bottom).offset(14)
            make.leading.trailing.equalToSuperview().inset(12)
            make.bottom.equalToSuperview()
        }
        
        let chipsContainer = UIView()
        content.addArrangedSubview(chipsContainer)
        
        chipsScroll.showsHorizontalScrollIndicator = false
        chipsScroll.alwaysBounceVertical = true
        chipsContainer.addSubview(chipsScroll)
        chipsScroll.snp.makeConstraints { $0.edges.equalToSuperview() }
        
        chipsScroll.addSubview(chipsStack)
        chipsStack.axis = .horizontal
        chipsStack.alignment = .fill
        chipsStack.distribution = .fill
        chipsStack.spacing = 10
        chipsStack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalToSuperview()
        }
        
        content.addArrangedSubview(listStack)
        listStack.axis = .vertical
        listStack.spacing = 12
    }
    
    private func loadAvatar() {
        guard let url = avatarURL else { return }
        let req = ImageRequest(url: url)
        ImagePipeline.shared.loadImage(with: req) { [weak self ] result in
            switch result {
            case .success(let r):
                self?.avatar.image = r.image
                case .failure:
                self?.avatar.image = UIImage(systemName: "person.crop.circle")
            }
        }
    }
    
    private func renderChips() {
        chipsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        guard !episodes.isEmpty else {
            let placeholder = chipView(text: "No episodes")
            chipsStack.addArrangedSubview(placeholder)
            placeholder.snp.makeConstraints { $0.edges.equalTo(36) }
            return
        }
        for ep in episodes {
            let v = chipView(text: ep.code)
            chipsStack.addArrangedSubview(v)
            v.snp.makeConstraints { $0.edges.equalTo(36) }
        }
    }
    
    private func chipView(text: String) -> UIView {
        let container = UIView()
        container.layer.cornerRadius = 18
        container.layer.masksToBounds = true
        
        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialDark))
        container.addSubview(blur)
        blur.snp.makeConstraints { $0.edges.equalToSuperview() }
        
        let stroke = CAShapeLayer()
        stroke.strokeColor = RMTheme.portal2.withAlphaComponent(0.35).cgColor
        stroke.fillColor = UIColor.clear.cgColor
        stroke.lineWidth = 1
        container.layer.addSublayer(stroke)
        container.layoutSubviewsCallBack = { [weak container] in
            guard let c = container else { return }
            stroke.path = UIBezierPath(roundedRect: c.bounds, cornerRadius: 18).cgPath
        }
        
        
        let label = UILabel()
        label.text = text
        label.textColor = .white
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        
        blur.contentView.addSubview(label)
        label.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(12)
            make.centerY.equalToSuperview()
        }
        return container
    }
    
    private func renderList() {
        listStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for ep in episodes {
            let card = GlassCardView()
            let vStack = UIStackView()
            vStack.axis = .vertical
            vStack.spacing = 4
            
            let name = UILabel()
            name.textColor = .white
            name.font = .systemFont(ofSize: 16, weight: .semibold)
            name.text = ep.name
            
            let meta = UILabel()
            meta.textColor = UIColor.white.withAlphaComponent(0.7)
            meta.font = .systemFont(ofSize: 13, weight: .regular)
            meta.text = "\(ep.name) • \(ep.airDate)"
            
            vStack.addArrangedSubview(name)
            vStack.addArrangedSubview(meta)
            
            card.contentStack.addArrangedSubview(vStack)
            listStack.addArrangedSubview(card)
        }
    }
}
// MARK: - Utility: observe layout for CAShapeLayer stroking
private var layoutKey: UInt8 = 0
private typealias LayoutCallBack = () -> Void
private extension UIView {
    var layoutSubviewsCallBack: LayoutCallBack? {
        get { objc_getAssociatedObject(self, &layoutKey) as? LayoutCallBack }
        set {
            objc_setAssociatedObject(self, &layoutKey, newValue, .OBJC_ASSOCIATION_COPY_NONATOMIC)
            if newValue != nil {
                swizzleLayoutIfNeeded()
            }
        }
    }
    
    private static var didSwizzle = false
    private func swizzleLayoutIfNeeded() {
        guard !Self.didSwizzle else { return }
        Self.didSwizzle = true
        let original = class_getInstanceMethod(UIView.self, #selector(UIView.layoutSubviews))!
        let swizzled = class_getInstanceMethod(UIView.self, #selector(UIView._rm_layoutSubviews))!
        method_exchangeImplementations(original, swizzled)
    }
    
    @objc func _rm_layoutSubviews() {
        _rm_layoutSubviews()
        layoutSubviewsCallBack?()
    }
}
