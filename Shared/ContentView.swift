// Your task is to finish this application to satisfy requirements below and make it look like on the attached screenshots. Try to use 80/20 principle.
// Good luck! 🍀

// 1. Setup UI of the ContentView. Try to keep it as similar as possible.
// 2. Subscribe to the timer and count seconds down from 60 to 0 on the ContentView.
// 3. Present PaymentModalView as a sheet after tapping on the "Open payment" button.
// 4. Load payment types from repository in PaymentInfoView. Show loader when waiting for the response. No need to handle error.
// 5. List should be refreshable.
// 6. Show search bar for the list to filter payment types. You can filter items in any way.
// 7. User should select one of the types on the list. Show checkmark next to the name when item is selected.
// 8. Show "Done" button in navigation bar only if payment type is selected. Tapping this button should hide the modal.
// 9. Show "Finish" button on ContentScreen only when "payment type" was selected.
// 10. Replace main view with "FinishView" when user taps on the "Finish" button.

import SwiftUI
import Combine

class Model: ObservableObject {

    let processDurationInSeconds: Int = 60
    var repository: PaymentTypesRepository = PaymentTypesRepositoryImplementation()
    var cancellables: [AnyCancellable] = []


    var showModal = false

    init() {
//        Timer.publish(every: 1, on: .main, in: .common)
//            .autoconnect()
//            .store(in: &cancellables)
    }
}

struct ContentView: View {
//    enum States {
//        case loading
//        case failure // should have a parameter
//        case success([PaymentType])
//        case paymentSelected
//        case finished
//    }
    @State private var timeRemaining: Int // Start from 60 seconds
    @State private var timer: Timer?
    @State private var isActive = false
//    @State private var state = States.loading
    @State private var model: Model
    @State private var selectedID: String? = nil

    @State private var isLoading = true
    @State var types: [PaymentType] = []
    @State private var hasFailed = false
    @State private var hasFinished = false

    // Reset the timer to 60 seconds
    private func resetTimer() {
        timer?.invalidate()
        timeRemaining = 60
        isActive = false
    }

    init(model: Model) {
        self.model = model
        timeRemaining = model.processDurationInSeconds
    }

    var body: some View {
        ZStack {
            Color.blue
                .ignoresSafeArea() // Makes background fill entire screen
            VStack {
                if hasFinished {
                    FinishView()
                } else {
                    if selectedID == nil {
                        if timeRemaining > 0 {
                            // Seconds should count down from 60 to 0
                            Text("You have only \(timeRemaining) seconds left to get the discount")
                                .font(.system(size: 48, weight: .bold, design: .monospaced))
                                .padding()
                        } else {
                            // TODO: ask product owner what to do when user was not reactive to the ttl strategy
                        }
                    }
                    if !isLoading {
                        Button("Open payment", action: {
                            model.showModal = true
                        })
                        .frame(maxWidth: .infinity)
                        .frame(height: 55)
                        .background(Color.white)
                        .cornerRadius(8)
                        .foregroundColor(.blue)
                        .padding()
                        .scenePadding(.horizontal)
                        .sheet(isPresented: $model.showModal) {
                            PaymentModalView(selectedItemID: $selectedID, items: $types, model: $model, refresher: refresh)
                        }
                    }

                    if hasFailed {
                        Text("Failed to [re]load payments.")
                    }

                    if selectedID != nil {
                        // Visible only if payment type is selected
                        Button("Finish", action: {
                            hasFinished = true
                        })
                        .frame(maxWidth: .infinity)
                        .frame(height: 55)
                        .background(Color.white)
                        .cornerRadius(8)
                        .foregroundColor(.blue)
                        .padding()
                        .scenePadding(.horizontal)
                    }
                }
            }
            .onAppear {
                refresh()
                startTimer()
            }
            .onDisappear {
                timer?.invalidate() // Stop timer when view disappears
            }
        }
    }

    func refresh() {
        model.repository.getTypes(completion: { outcome in
            switch outcome {
            case .success(let types):
                self.types = types
                isLoading = false

            case .failure(_):
                hasFailed = true
            }
        })
    }

    // Format seconds into "0:00" style
    private func timeString(time: Int) -> String {
        let minutes = time / 60
        let seconds = time % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    // Start or resume the countdown
    private func startTimer() {
        guard !isActive else { return }

        isActive = true
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                timer?.invalidate()
                isActive = false
            }
        }
    }
}

struct FinishView: View {
    var body: some View {
        Text("Congratulations")
    }
}

struct PaymentModalView : View {

    @Binding var selectedItemID: String?
    @Binding var items: [PaymentType]
    @Binding var model: Model
    var refresher: () -> ()

//    init(selectedItemID: Binding<String?>, items: Binding<[PaymentType]>, refresher: Binding<() -> ()>) {
//        self._selectedItemID = selectedItemID
//        self._items = items
//    }

    var body: some View {
        NavigationView {
            PaymentInfoView(selectedItemID: $selectedItemID, items: $items, model: $model, refresher: refresher)
        }
    }
}

struct PaymentInfoView: View {
    @Binding var selectedItemID: String?
    @Binding var items: [PaymentType]
    @Binding var model: Model
    var refresher: () -> ()
    @State private var searchText: String = ""
    var filteredItems: [PaymentType] {
        if searchText.isEmpty {
            return items
        } else {
            return items.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }


    var body: some View {
        // Load payment types when presenting the view. Repository has 2 seconds delay.
        // User should select an item.
        // Show checkmark in a selected row.
        //
        // No need to handle error.
        // Use refreshing mechanism to reload the list items.
        // Show loader before response comes.
        // Show search bar to filter payment types
        //
        // Finish button should be only available if user selected payment type.
        // Tapping on Finish button should close the modal.
        VStack {
            TextField("Payment info", text: $searchText)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)
                .background(Color.clear)
            List {
                ForEach(filteredItems) { item in
                    HStack {
                        HStack {
                            Text(item.name)
                            Spacer()
                            Image(systemName: selectedItemID == item.id ? "checkmark" : "")
                                .foregroundColor(selectedItemID == item.id ? .blue : .gray)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedItemID = item.id
                    }
                }
            }
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always))
            .refreshable {
                refresher()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if selectedItemID != nil {
                        Button("Done") {
                            model.showModal = false
                        }
                    }
                }
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static let sut = Model()
    static var previews: some View {
        ContentView(model: sut)
    }
}
