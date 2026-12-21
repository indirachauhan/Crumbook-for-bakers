import SwiftUI

/// B-02, B-27: products for the three MVP types, option groups, and custom request-form questions.
struct ProductsView: View {
    @Environment(BakeryStore.self) private var store

    var body: some View {
        @Bindable var store = store
        List {
            ForEach(ProductType.allCases) { type in
                Section(type.rawValue) {
                    ForEach(store.products.indices.filter { store.products[$0].type == type }, id: \.self) { index in
                        let product = store.products[index]
                        NavigationLink {
                            ProductEditorView(product: $store.products[index])
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: type.symbol)
                                    .foregroundStyle(Theme.accent)
                                    .frame(width: 34, height: 34)
                                    .background(Theme.accentSoft, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(product.name).font(.body.weight(.medium))
                                    Text("From \(product.basePrice.money) / \(product.unit) · \(product.leadTimeDays)-day lead time")
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if !product.isActive { Pill(text: "Hidden", tint: Theme.neutral) }
                            }
                        }
                    }
                    Button {
                        store.products.append(Product(type: type, name: "New \(type.rawValue.lowercased())",
                                                      unit: type.defaultUnit, basePrice: 0))
                    } label: {
                        Label("Add \(type.rawValue.lowercased())", systemImage: "plus.circle")
                    }
                }
            }
        }
        .navigationTitle("Products")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ProductEditorView: View {
    @Binding var product: Product

    var body: some View {
        Form {
            Section("Basics") {
                TextField("Name", text: $product.name)
                Picker("Type", selection: $product.type) {
                    ForEach(ProductType.allCases) { Text($0.rawValue).tag($0) }
                }
                TextField("Sold by (e.g. each, dozen)", text: $product.unit)
                LabeledContent("Starting price") {
                    TextField("0", value: $product.basePrice, format: .currency(code: "USD"))
                        .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                }
                Stepper("Minimum order: \(product.minimum)", value: $product.minimum, in: 1...100)
                Stepper("Lead time: \(product.leadTimeDays) days", value: $product.leadTimeDays, in: 1...60)
                Toggle("Show on my shop page", isOn: $product.isActive)
            }

            Section {
                ForEach($product.optionGroups) { $group in
                    NavigationLink {
                        OptionGroupEditor(group: $group)
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(group.name)
                            Text(group.options.map(\.name).joined(separator: ", "))
                                .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                        }
                    }
                }
                .onDelete { product.optionGroups.remove(atOffsets: $0) }
                Button {
                    product.optionGroups.append(OptionGroup(name: "New option"))
                } label: { Label("Add option group", systemImage: "plus.circle") }
            } header: {
                Text("Options customers choose")
            } footer: {
                Text("For example size, tiers, flavor, filling, frosting or coating. Each option can add to the price.")
            }

            Section {
                NavigationLink {
                    FormQuestionsView(questions: $product.questions)
                } label: {
                    LabeledContent("Custom questions", value: "\(product.questions.count)")
                }
            } footer: {
                Text("Extra questions on the request form, such as the occasion or whether the cake will travel.")
            }
        }
        .navigationTitle(product.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct OptionGroupEditor: View {
    @Binding var group: OptionGroup

    var body: some View {
        Form {
            Section {
                TextField("Group name", text: $group.name)
                Toggle("Required", isOn: $group.isRequired)
                Stepper("Customer can pick up to \(group.maxPicks)", value: $group.maxPicks, in: 1...5)
            }
            Section("Choices") {
                ForEach($group.options) { $option in
                    HStack {
                        TextField("Choice", text: $option.name)
                        TextField("+$0", value: $option.priceDelta, format: .currency(code: "USD"))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 90)
                            .foregroundStyle(.secondary)
                    }
                }
                .onDelete { group.options.remove(atOffsets: $0) }
                .onMove { group.options.move(fromOffsets: $0, toOffset: $1) }
                Button { group.options.append(ProductOption(name: "")) } label: {
                    Label("Add choice", systemImage: "plus.circle")
                }
            }
        }
        .navigationTitle(group.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { EditButton() }
    }
}

/// B-27: custom questions shown on the customer request form.
struct FormQuestionsView: View {
    @Binding var questions: [FormQuestion]
    @State private var showAdd = false

    var body: some View {
        List {
            if questions.isEmpty {
                ContentUnavailableView("No custom questions", systemImage: "questionmark.bubble",
                                       description: Text("Add questions you always need answered before quoting."))
            }
            ForEach($questions) { $question in
                VStack(alignment: .leading, spacing: 6) {
                    TextField("Question", text: $question.text).font(.body.weight(.medium))
                    HStack {
                        Picker("Answer type", selection: $question.kind) {
                            ForEach(QuestionKind.allCases) { Text($0.rawValue).tag($0) }
                        }
                        .labelsHidden()
                        Spacer()
                        Toggle("Required", isOn: $question.isRequired).fixedSize()
                    }
                    .font(.subheadline)
                    if question.kind == .choice {
                        TextField("Choices, separated by commas", text: Binding(
                            get: { question.choices.joined(separator: ", ") },
                            set: { text in
                                question.choices = text.split(separator: ",").map { part in
                                    part.trimmingCharacters(in: .whitespaces)
                                }
                            }
                        ))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
            .onDelete { questions.remove(atOffsets: $0) }
            .onMove { questions.move(fromOffsets: $0, toOffset: $1) }

            Button {
                questions.append(FormQuestion(text: ""))
            } label: { Label("Add question", systemImage: "plus.circle") }
        }
        .navigationTitle("Custom questions")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { EditButton() }
    }
}

#Preview {
    NavigationStack { ProductsView() }.environment(BakeryStore())
}
