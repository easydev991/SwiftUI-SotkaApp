import Foundation
@testable import SotkaWatch_Watch_App

struct SentWorkoutResult {
    let day: Int
    let result: WorkoutResult
    let executionType: ExerciseExecutionType
    let trainings: [WorkoutPreviewTraining]
    let comment: String?
}

/// Мок для WatchConnectivityService для тестирования
@MainActor
final class MockWatchConnectivityService: WatchConnectivityServiceProtocol {
    var currentDay: Int?
    var currentActivity: DayActivityType?
    var restTime: Int?
    var onCurrentActivityChanged: ((DayActivityType?) -> Void)?
    var onWorkoutDataReceived: ((WorkoutDataResponse) -> Void)?
    var shouldSucceed = true
    var mockError: Error?
    var mockCurrentActivity: DayActivityType?
    var mockWorkoutData: WorkoutData?
    var mockWorkoutExecutionCount: Int?
    var mockWorkoutComment: String?

    private(set) var sentActivityType: (day: Int, activityType: DayActivityType)?
    var requestCurrentActivityDelay: UInt64 = 0
    private(set) var requestedCurrentActivityCallCount = 0
    private(set) var requestedWorkoutDataDay: Int?
    private(set) var sentWorkoutResult: SentWorkoutResult?
    private(set) var deletedActivityDay: Int?

    func sendActivityType(day: Int, activityType: DayActivityType) async throws {
        sentActivityType = (day, activityType)
        if !shouldSucceed {
            throw mockError ?? WatchConnectivityError.sessionUnavailable
        }
    }

    func requestCurrentActivity(day _: Int) async throws -> DayActivityType? {
        requestedCurrentActivityCallCount += 1
        if requestCurrentActivityDelay > 0 {
            try await Task.sleep(nanoseconds: requestCurrentActivityDelay)
        }
        if !shouldSucceed {
            throw mockError ?? WatchConnectivityError.sessionUnavailable
        }
        return mockCurrentActivity
    }

    func requestWorkoutData(day: Int) async throws -> WorkoutDataResponse {
        requestedWorkoutDataDay = day
        if !shouldSucceed {
            throw mockError ?? WatchConnectivityError.sessionUnavailable
        }
        guard let mockWorkoutData else {
            throw WatchConnectivityError.invalidResponse
        }
        return WorkoutDataResponse(
            workoutData: mockWorkoutData,
            executionCount: mockWorkoutExecutionCount,
            comment: mockWorkoutComment
        )
    }

    func sendWorkoutResult(
        day: Int,
        result: WorkoutResult,
        executionType: ExerciseExecutionType,
        trainings: [WorkoutPreviewTraining],
        comment: String?
    ) async throws {
        sentWorkoutResult = SentWorkoutResult(
            day: day,
            result: result,
            executionType: executionType,
            trainings: trainings,
            comment: comment
        )
        if !shouldSucceed {
            throw mockError ?? WatchConnectivityError.sessionUnavailable
        }
    }

    func deleteActivity(day: Int) async throws {
        deletedActivityDay = day
        if !shouldSucceed {
            throw mockError ?? WatchConnectivityError.sessionUnavailable
        }
    }
}
