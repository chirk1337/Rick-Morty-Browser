//
//  ViewModelRM.swift
//  Rick & Morty Browser
//
//  Created by Анатолий Чириков on 23.09.2025.
//

import Foundation

protocol ViewModelRMProtocol {
    var onItems: (([GeneralRMViewModel]) -> Void)? { get set}
    var onLoading: ((Bool) -> Void)? { get set}
    var onError: ((String) -> Void)? { get set}
    var onShowDetail: ((DetailRMViewModel) -> Void)? { get set}
    
    func viewDidLoad()
    func reload()
    func numberOfItems() -> Int
    func item(at index: Int) -> GeneralRMViewModel
    func didSelectItem(at index: Int)
    func loadNextPageIfNeeded(currentIndex: Int)
}
@MainActor
final class ViewModelRM: ViewModelRMProtocol {
    var onItems: (([GeneralRMViewModel]) -> Void)?
    var onLoading: ((Bool) -> Void)?
    var onError: ((String) -> Void)?
    var onShowDetail: ((DetailRMViewModel) -> Void)?
    
    private let service: RMCharacterServicing
    private var characters: [RMCharacter] = []
    private var items: [GeneralRMViewModel] = []
    private var page = 1
    private var isloading = false
    private var hasMore = false
    
    init(service: RMCharacterServicing) {
        self.service = service
    }
    
    func viewDidLoad() {
        load(page: 1, reset: true)
    }
    
    func reload() {
        load(page: 1, reset: true)
    }
    
    func numberOfItems() -> Int {
        items.count
    }
    
    func item(at index: Int) -> GeneralRMViewModel {
        items[index]
    }
    
    func didSelectItem(at index: Int) {
        guard characters.indices.contains(index) else { return }
        onShowDetail?(DetailRMViewModel(character: characters[index]))
    }
    
    func loadNextPageIfNeeded(currentIndex: Int) {
        guard hasMore, !isloading, currentIndex >= items.count - 5 else { return }
        load(page: page + 1, reset: false)
    }
    
    private func load(page: Int, reset: Bool) {
        guard !isloading else { return }
        isloading = true
        onLoading?(true)

        
        
        service.fetchCharacters(page: page) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case.success(let pageData):
                Task { @MainActor in
                    self.isloading = false
                    self.onLoading?(false)
                    
                    if reset {
                        self.characters = pageData.results
                        self.items = pageData.results.map(GeneralRMViewModel.init(character:))
                    } else {
                        self.characters += pageData.results
                        self.items += pageData.results.map(GeneralRMViewModel.init(character:))
                    }
                    self.page = page
                    self.hasMore = pageData.info.next != nil
                    self.onItems?(self.items)
                }
            case .failure(let error):
                Task { @MainActor in 
                self.isloading = false
                self.onLoading?(false)
                self.onError?(error.localizedDescription)
            }
            }
        }
    }
}
