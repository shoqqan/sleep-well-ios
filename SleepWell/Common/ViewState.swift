import Foundation

/// What a screen that loads data is showing right now.
enum ViewState<Content> {
    case loading
    case loaded(Content)
    case empty(String)
    case error(String)
}
