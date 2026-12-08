import Foundation
import Observation
import YamiboXCore

@MainActor
@Observable
final class ForumRankListViewModel {
    private(set) var target: ForumRankListTarget
    private(set) var page: ForumRankListPage?
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var errorDetails: LoadFailureDetails?
    @ObservationIgnored private let repositoryProvider: @Sendable () async -> any ForumRankListLoading
    @ObservationIgnored private var generation = 0
    @ObservationIgnored private var loadTask: Task<Void, Never>?

    init(target: ForumRankListTarget, dependencies: ForumDependencies) {
        self.target = target
        repositoryProvider = { await dependencies.makeRankListRepository() }
    }

    func load() async {
        guard page == nil else { return }
        await fetch(target)
    }

    func refresh() async { await fetch(target) }
    func retry() async { await fetch(target) }

    func select(_ option: ForumRankListOption) async {
        guard option.target != target || errorMessage != nil else { return }
        await fetch(option.target)
    }

    func cancel() {
        generation += 1
        loadTask?.cancel()
        loadTask = nil
        if isLoading, let page { target = page.target }
        isLoading = false
    }

    private func fetch(_ requested: ForumRankListTarget) async {
        guard !Task.isCancelled else { return }
        cancel()
        let requestGeneration = generation
        target = requested
        isLoading = true
        errorMessage = nil
        errorDetails = nil
        let task = Task { [weak self] in
            guard let self else { return }
            do {
                let repository = await repositoryProvider()
                try Task.checkCancellation()
                let result = try await repository.fetchRankList(target: requested)
                guard !Task.isCancelled, generation == requestGeneration else { return }
                page = result
                ForumRankListLastTarget.set(requested)
            } catch {
                guard !Task.isCancelled, generation == requestGeneration,
                      !LoadDiagnosticError.isCancellation(error) else { return }
                errorMessage = error.localizedDescription
                errorDetails = LoadFailureDetails(error: error)
            }
        }
        loadTask = task
        await withTaskCancellationHandler {
            await task.value
        } onCancel: { task.cancel() }
        guard generation == requestGeneration else { return }
        loadTask = nil
        isLoading = false
    }
}
