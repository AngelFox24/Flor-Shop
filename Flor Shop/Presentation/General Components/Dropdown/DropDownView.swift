import SwiftUI

struct DropDownView<T: Listable>: View {
    // Customation Properties
    var hind: String
    var options: [T]
    var anchor : Anchor = .bottom
    var cornerRadius: CGFloat = 25
    @Binding var selection: T?
    // View Properties
    @State private var showOptions: Bool = false
    // Environment Scheme
    @Environment(\.colorScheme) private var scheme
    @SceneStorage("drop_down_zindex") private var index = 1000.0
    @State private var zIndex: Double = 1000.0
    // Floating title Properties
    private let fieldHeight: CGFloat = 42
    private let floatingTitleSpace: CGFloat = 24
    private var isTitleFloating: Bool { selection != nil }
    /// When the options open towards the top they cover the floating title, so the title must stay behind them
    private var keepsTitleBehindOptions: Bool { showOptions && anchor == .top }
    var body: some View {
        GeometryReader {
            let size = $0.size
            ZStack(alignment: .top) {
                VStack(spacing: 0) {
                    if showOptions && anchor == .top {
                        OptionView()
                    }
                    HStack(alignment: .center, spacing: 0) {
                        Spacer()
                        Text(selection?.name ?? "")
                            .font(.custom("Artifika-Regular", size: 20))
                            .foregroundStyle(Color.black)
                            .lineLimit(1)
                        Spacer()
                        Image(systemName: "chevron.down")
                            .font(.title3)
                            .foregroundStyle(selection == nil ? .gray : Color.primary)
                            .rotationEffect(.init(degrees: showOptions ? -180 : 0))
                    }
                    .padding(.horizontal, 15)
                    .frame(width: size.width, height: fieldHeight)
                    .background(scheme == .dark ? .black : .white)
                    .contentShape(.rect)
                    .onTapGesture {
                        index += 1
                        zIndex = index
                        withAnimation(.snappy) {
                            showOptions.toggle()
                        }
                    }
                    .zIndex(10)
                    if showOptions && anchor == .bottom {
                        OptionView()
                    }
                }
                .clipped()
                .contentShape(.rect)
                .background((scheme == .dark ? Color.black : Color.white).shadow(.drop(color: .primary.opacity(0.15), radius: 4)), in: .rect(cornerRadius: cornerRadius))
                .frame(height: fieldHeight, alignment: anchor == .top ? .bottom : .top)
                .padding(.top, floatingTitleSpace)
                .zIndex(keepsTitleBehindOptions ? 1 : 0)
                
                /// Floating title: it starts centered in the selector and moves up to the title position once an option is selected
                Text(hind)
                    .font(.custom("Artifika-Regular", size: isTitleFloating ? 14 : 20))
                    .foregroundStyle(Color.textFieldTittle)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: isTitleFloating ? .leading : .center)
                    .padding(.horizontal, isTitleFloating ? 10 : 0)
                    .frame(height: fieldHeight)
                    .offset(y: floatingTitleSpace + (isTitleFloating ? -34 : 0))
                    .opacity(keepsTitleBehindOptions ? 0 : 1)
                    .allowsHitTesting(false)
                    .animation(.easeOut(duration: 0.2), value: isTitleFloating)
                    .animation(.easeOut(duration: 0.2), value: keepsTitleBehindOptions)
            }
        }
        .frame(height: fieldHeight + floatingTitleSpace)
        .zIndex(zIndex)
    }
    
    /// Options View
    @ViewBuilder
    func OptionView() -> some View {
        let maxLines = 5
        VStack(spacing: 10) {
            ScrollView {
                ForEach(options, id: \.identifier) { option in
                    HStack(spacing: 0) {
                        Text(option.name)
                            .font(.custom("Artifika-Regular", size: 20))
                            .lineLimit(1)
                        Spacer(minLength: 0)
                        Image(systemName: "checkmark")
                            .foregroundStyle(Color.primary)
                            .font(.body)
                            .opacity(selection?.identifier == option.identifier ? 1 : 0)
                    }
                    .foregroundStyle(selection?.identifier == option.identifier ? Color.primary : Color.gray)
                    .animation(.none, value: selection?.identifier)
                    .frame(height: 40)
                    .contentShape(.rect)
                    .onTapGesture {
                        withAnimation(.snappy) {
                            selection = option
                            showOptions = false
                        }
                    }
                }
            }
            .scrollIndicators(ScrollIndicatorVisibility.hidden)
            .frame(height: options.count > maxLines ? CGFloat(maxLines) * 40 + 10 : CGFloat(options.count) * 40 + 10)
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 5)
        .transition(.move(edge: anchor == .top ? .bottom : .top))
    }
    
    enum Anchor {
        case top
        case bottom
    }
}

#Preview {
    @Previewable @State var selected2: Local?
    @Previewable @State var name = ""
    @Previewable @State var ed = false
    VStack {
        Spacer()
        DropDownView(
            hind: "Select",
            options: [
                Local(name: "Youtube"),
                Local(name: "Google"),
                Local(name: "Apple"),
                Local(name: "Apple"),
                Local(name: "Apple"),
                Local(name: "Apple"),
                Local(name: "Apple"),
                Local(name: "Apple"),
                Local(name: "Apple"),
                Local(name: "Apple"),
                Local(name: "Apple"),
                Local(name: "Apple"),
                Local(name: "Apple"),
                Local(name: "Apple2")
            ],
            anchor: .top,
            selection: $selected2
        )
        CustomTextField(value: $name, edited: $ed)
        Spacer()
    }
//    .background(Color.gray)
}
