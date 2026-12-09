import Foundation

struct Reward: Decodable, Equatable {
    let stage: SleepStage
    let coins: Int
}

struct Streak: Decodable, Equatable {
    let current: Int
    let best: Int
    let extended: Bool
}

struct FinishSleepResponse: Decodable, Equatable {
    let session: SleepSession
    let reward: Reward
    let streak: Streak
    let coins: Int
}
