import SwiftUI

struct TestView: View {
    var body: some View {
        VStack {
            Text("TEST VIEW")
                .padding()
                .font(.largeTitle)
                .foregroundStyle(.white)
            AsyncImage(url: URL(
                string: "https://assets.clevelandclinic.org/transform/LargeFeatureImage/3d331791-e4a5-4ec7-906a-e56773ad7b7d/couple-jogging-1440409323"
            ))
        }
    }
}

#Preview {
    ZStack {
        Color(.black)
        TestView()
    }
}
