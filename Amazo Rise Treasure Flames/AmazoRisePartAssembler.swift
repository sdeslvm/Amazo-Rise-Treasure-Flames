import Foundation
import SwiftUI

struct AmazoRiseEntryScreen: View {
    @StateObject private var loader: AmazoRiseWebLoader

    init(loader: AmazoRiseWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            AmazoRiseWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                AmazoRiseProgressIndicator(value: percent)
            case .failure(let err):
                AmazoRiseErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                AmazoRiseOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct AmazoRiseProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            AmazoRiseLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct AmazoRiseErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct AmazoRiseOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}

