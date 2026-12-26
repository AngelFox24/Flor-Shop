import SwiftUI
import AVFoundation

struct EmployeeView: View {
    let ses: SessionContainer
    let showMenu: () -> Void
    var body: some View {
        ViewModelView { viewModel, binding in
            EmployeeListController(employeeViewModel: binding)
                .navigationTitle("Empleados")
                .navigationBarTitleDisplayMode(.inline)
                .searchable(text: binding.searchText, placement: .toolbar)
                .searchToolbarBehavior(.minimize)
                .alert(alert: binding.alert, alertInfo: viewModel.alertInfo)
                .toolbar {
                    LogoToolBar(action: showMenu)
                    MainBottomToolbar(destination: .inviteEmployee)
                }
                .task {
                    do {
                        try await viewModel.fetchListEmployees()
                    } catch {
                        guard !Task.isCancelled else { return }
                        await viewModel.handle(error)
                    }
                }
        } factory: {
            EmployeeViewModelFactory.getEmployeeViewModel(sessionContainer: ses)
        }
    }
}

#Preview {
    EmployeeView(ses: SessionContainer.preview, showMenu: {})
}

struct EmployeeListController: View {
    @Binding var employeeViewModel: EmployeeViewModel
    var body: some View {
        VStack(spacing: 0) {
            if employeeViewModel.employeeList.count == 0 {
                VStack {
                    Image("groundhog_finding")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 300, height: 300)
                    Text("No hay empleados aún.")
                        .foregroundColor(.black)
                        .padding(.horizontal, 20)
                        .font(.custom("Artifika-Regular", size: 18))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(employeeViewModel.employeeList) { employee in
                        let _ = print("Empleado: \(employee.name)")
                        CardViewTipe1(
                            imageUrl: employee.imageUrl,
                            topStatusColor: .green,
                            topStatus: "Falta de estatus",
                            mainText: employee.name + " " + (employee.lastName),
                            secondaryText: employee.role.roleName,
                            size: 80
                        )
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 5, leading: 0, bottom: 5, trailing: 0))
                        .listRowBackground(Color.background)
                        .contextMenu {
                            if let employeeCic = employee.employeeCic {
                                NavigationButton(push: .editEmployee(employeeCic: employeeCic)) {
                                    Text("Editar empleado")
                                }
                            }
                        }
                    }
                }
                .scrollIndicators(ScrollIndicatorVisibility.hidden)
                .listStyle(PlainListStyle())
            }
        }
        .padding(.horizontal, 10)
    }
}

