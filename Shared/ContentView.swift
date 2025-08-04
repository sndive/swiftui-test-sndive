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


    init() {
//        Timer.publish(every: 1, on: .main, in: .common)
//            .autoconnect()
//            .store(in: &cancellables)
    }
}

struct ContentView: View {
    enum States {
        case loading
        case failure // should have a parameter
        case success([PaymentType])
        case paymentSelected
    }
    @State private var timeRemaining: Int // Start from 60 seconds
    @State private var timer: Timer?
    @State private var isActive = false
    @State private var state = States.loading
    @State private var model: Model
    @State private var selectedID: UUID? = nil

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
        VStack {
            switch state {
            case .loading:
                // Seconds should count down from 60 to 0
                Text("You have only 60 seconds left to get the discount")

                Text(timeString(time: timeRemaining))
                    .font(.system(size: 48, weight: .bold, design: .monospaced))
                    .padding()

                Button("Open payment", action: {})

            case .failure:
                Text("Failed to load payments")

            case .success(let items):
                VStack {
                    PaymentModalView(items: $items, selectedItemID: $selectedID)

                    Button(action: {
                        // Action when button is tapped
                        print("Selected items: \(selectedItems.map { $0.name })")
                    }) {
                        Text("Continue")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(selectedItems.isEmpty ? Color.gray : Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                    .padding()
                    .disabled(selectedItems.isEmpty)
                }


                
                PaymentInfoView()

            case .paymentSelected:
                // Visible only if payment type is selected
                Button("Finish", action: {})
            }
        }
        .onAppear {
            model.repository.getTypes(completion: { outcome in
                switch outcome {
                case .success(let types):
                    state = .success(types)
                case .failure(_):
                    state = .failure
                }
            })
            startTimer()
        }
        .onDisappear {
            timer?.invalidate() // Stop timer when view disappears
        }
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
    @Binding private var items: [PaymentType]

    var body: some View {
        NavigationView {
            PaymentInfoView(items: $items)
        }
    }
}

struct PaymentInfoView: View {
    @Binding var selectedItemID: UUID?
    @Binding var items: [PaymentType]

//    init(items: [PaymentType]) {
//
//    }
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
        List {
            ForEach(items) { item in
                HStack {
                    Text(item.name)
                    Spacer()
                    Image(systemName: selectedItemID == item.id ? "largecircle.fill.circle" : "circle")
                        .foregroundColor(selectedItemID == item.id ? .blue : .gray)
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedItemID = item.id
                }
            }
        }


        Button(action: {
            if let selected = items.first(where: { $0.id == selectedItemID }) {
                print("Selected item: \(selected.name)")
            }
        }) {
            Text("Continue")
                .frame(maxWidth: .infinity)
                .padding()
                .background(selectedItemID == nil ? Color.gray : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(8)
        }
        .padding()
        .disabled(selectedItemID == nil)
        .navigationTitle("Payment info")
        .navigationBarItems(trailing: Button("Done", action: {}))
    }
}

struct ContentView_Previews: PreviewProvider {
    static let sut = Model()
    static var previews: some View {
        ContentView(model: sut)
    }
}
