//import SwiftUI
//
//struct RoleCardView: View {
//    var mainText: String
//    let size: CGFloat = 50
//    var body: some View {
//        HStack{
//            Text(mainText)
//                .foregroundColor(.black)
//                .font(.custom("Artifika-Regular", size: 16))
//                .lineLimit(1)
//            Spacer()
//        }
//        .padding(.vertical, 14)
//        .padding(.horizontal, 10)
//        .background(.white)
//        .clipShape(RoundedRectangle(cornerRadius: 25))
//    }
//}
//
//#Preview {
//    @Previewable @State var mainRouter = FlorShopRouter.previewRouter()
//    VStack {
//        Spacer()
//        NavigationButton(destination: .push(.editRole(roleCic: nil))) {
//            RoleCardView(mainText: "Nombre test")
//        }
//        Spacer()
//    }
//    .background(Color.background)
//    .environment(mainRouter)
//}
