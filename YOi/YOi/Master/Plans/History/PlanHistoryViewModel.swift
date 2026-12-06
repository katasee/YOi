import Foundation
import Observation

@MainActor
@Observable
final class PlanHistoryViewModel {
    private(set) var isDeleted = false
    private(set) var failure: PlansFailure?
    private var loadedTemplate: EventTemplate?
    private var events: [PlanEvent]?
    private var templateListenerFailed = false
    private var eventsListenerFailed = false

    var hasFailed: Bool {
        templateListenerFailed || eventsListenerFailed
    }

    var template: EventTemplate? {
        hasFailed ? nil : loadedTemplate
    }

    var hasFailure: Bool {
        get { failure != nil }
        set { if newValue == false { failure = nil } }
    }

    private let templateId: String
    private let templateRepository: EventTemplateRepository
    private let eventRepository: EventRepository

    init(
        templateId: String,
        templateRepository: EventTemplateRepository,
        eventRepository: EventRepository
    ) {
        self.templateId = templateId
        self.templateRepository = templateRepository
        self.eventRepository = eventRepository
    }

    func observeTemplate() async {
        do {
            for try await updatedTemplate in templateRepository.observeTemplate(id: templateId) {
                if let updatedTemplate {
                    loadedTemplate = updatedTemplate
                } else if loadedTemplate != nil {
                    isDeleted = true
                }
                templateListenerFailed = false
            }
        } catch {
            templateListenerFailed = true
        }
    }

    func observeEvents() async {
        do {
            for try await updatedEvents in eventRepository.observeEvents() {
                events = updatedEvents.filter { $0.templateId == templateId }
                eventsListenerFailed = false
            }
        } catch {
            events = nil
            eventsListenerFailed = true
        }
    }

    func history(now: Date) -> PlanHistory? {
        guard hasFailed == false else { return nil }

        return events.map { PlanHistory(events: $0, now: now) }
    }

    func save(_ template: EventTemplate) {
        do {
            try templateRepository.update(template)
        } catch {
            failure = .save
        }
    }
}
