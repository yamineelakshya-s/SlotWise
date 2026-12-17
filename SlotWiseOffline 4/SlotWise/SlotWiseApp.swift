
import SwiftUI
import SwiftData

// MARK: - APP

@main
struct SlotWiseApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [
            Doctor.self,
            Appointment.self,
            BlockedTime.self
        ])
    }
}

// MARK: - MODELS

@Model
final class Doctor {
    @Attribute(.unique) var id: String
    var name: String
    var specialty: String
    var department: String
    var symbol: String
    var durationMinutes: Int
    var loginCode: String

    init(
        id: String,
        name: String,
        specialty: String,
        department: String,
        symbol: String,
        durationMinutes: Int,
        loginCode: String = "1234"
    ) {
        self.id = id
        self.name = name
        self.specialty = specialty
        self.department = department
        self.symbol = symbol
        self.durationMinutes = durationMinutes
        self.loginCode = loginCode
    }

    static let seed: [(String, String, String, String, Int)] = [
        ("Dr. Ananya Kumar", "General Physician", "General Medicine", "stethoscope", 15),
        ("Dr. Priya Sharma", "General Physician", "General Medicine", "stethoscope", 15),
        ("Dr. Arjun Raj", "General Physician", "General Medicine", "stethoscope", 15),
        ("Dr. Rahul Menon", "Cardiologist", "Cardiology", "heart.text.square", 30),
        ("Dr. Meera Iyer", "Dermatologist", "Dermatology", "cross.case", 30),
        ("Dr. Karthik Rao", "Pediatrician", "Pediatrics", "figure.child", 30),
        ("Dr. Nisha Devi", "Orthopedic", "Orthopedics", "figure.walk", 30),
        ("Dr. Vikram Das", "Neurologist", "Neurology", "brain.head.profile", 30),
        ("Dr. Kavitha Rao", "Gynecologist", "Gynecology", "cross.case.fill", 30),
        ("Dr. Sanjay Kumar", "ENT Specialist", "ENT", "ear", 30),
        ("Dr. Farah Ali", "Ophthalmologist", "Ophthalmology", "eye", 30),
        ("Dr. Naveen Kumar", "Dentist", "Dentistry", "mouth", 30),
        ("Dr. Divya Menon", "Psychiatrist", "Psychiatry", "brain", 30),
        ("Dr. Hari Prasad", "Gastroenterologist", "Gastroenterology", "stomach", 30),
        ("Dr. Joseph Mathew", "Pulmonologist", "Pulmonology", "lungs", 30),
        ("Dr. Asha Reddy", "Urologist", "Urology", "cross.case", 30)
    ]
}

@Model
final class Appointment {
    var id: UUID
    var doctorID: String
    var doctorName: String
    var specialty: String
    var patientName: String
    var patientPhone: String
    var appointmentDate: Date
    var status: String
    var createdAt: Date

    init(
        doctor: Doctor,
        patientName: String,
        patientPhone: String,
        date: Date
    ) {
        id = UUID()
        doctorID = doctor.id
        doctorName = doctor.name
        specialty = doctor.specialty
        self.patientName = patientName
        self.patientPhone = patientPhone
        appointmentDate = date
        status = "Upcoming"
        createdAt = .now
    }
}

@Model
final class BlockedTime {
    var id: UUID
    var doctorID: String
    var doctorName: String
    var startDate: Date
    var endDate: Date
    var reason: String

    init(
        doctor: Doctor,
        startDate: Date,
        endDate: Date,
        reason: String
    ) {
        id = UUID()
        doctorID = doctor.id
        doctorName = doctor.name
        self.startDate = startDate
        self.endDate = endDate
        self.reason = reason
    }
}

// MARK: - USER ROLE

enum UserRole: String, CaseIterable, Identifiable {
    case patient = "Patient"
    case doctor = "Doctor"
    case admin = "Admin"

    var id: String { rawValue }
}

// MARK: - ROOT VIEW

struct RootView: View {
    @Environment(\.modelContext) private var context
    @Query private var doctors: [Doctor]

    @State private var role: UserRole?
    @State private var selectedDoctorID = ""
    @State private var displayName = ""

    var body: some View {
        Group {
            if let role {
                switch role {
                case .patient:
                    PatientHomeView(
                        patientName: displayName.isEmpty ? "Guest Patient" : displayName,
                        onLogout: logout
                    )

                case .doctor:
                    DoctorHomeView(
                        doctorID: selectedDoctorID,
                        onLogout: logout
                    )

                case .admin:
                    AdminHomeView(onLogout: logout)
                }
            } else {
                LoginView(doctors: doctors) { newRole, name, doctorID in
                    displayName = name
                    selectedDoctorID = doctorID
                    role = newRole
                }
            }
        }
        .task {
            if doctors.isEmpty {
                for (index, item) in Doctor.seed.enumerated() {
                    let doctor = Doctor(
                        id: "doc\(index + 1)",
                        name: item.0,
                        specialty: item.1,
                        department: item.2,
                        symbol: item.3,
                        durationMinutes: item.4
                    )
                    context.insert(doctor)
                }

                try? context.save()
            }
        }
    }

    private func logout() {
        role = nil
        selectedDoctorID = ""
        displayName = ""
    }
}

// MARK: - LOGIN VIEW

struct LoginView: View {
    let doctors: [Doctor]
    let onEnter: (UserRole, String, String) -> Void

    @State private var role: UserRole = .patient
    @State private var name = ""
    @State private var phone = ""
    @State private var doctorID = ""
    @State private var code = ""
    @State private var showError = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color.blue.opacity(0.12),
                        Color.cyan.opacity(0.05)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 22) {
                    Image(systemName: "cross.case.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.blue)

                    Text("SlotWise")
                        .font(.largeTitle.bold())

                    Text("Hospital appointments, made simple")
                        .foregroundStyle(.secondary)

                    Picker("Account type", selection: $role) {
                        ForEach(UserRole.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)

                    VStack(spacing: 14) {
                        if role == .patient {
                            TextField("Your full name", text: $name)
                                .textFieldStyle(.roundedBorder)

                            TextField("10-digit phone number", text: $phone)
                                .keyboardType(.numberPad)
                                .textFieldStyle(.roundedBorder)

                        } else if role == .doctor {
                            Picker("Select your doctor account", selection: $doctorID) {
                                Text("Choose doctor").tag("")

                                ForEach(doctors) { doctor in
                                    Text(doctor.name).tag(doctor.id)
                                }
                            }
                            .pickerStyle(.menu)

                            SecureField("Demo access code (1234)", text: $code)
                                .textFieldStyle(.roundedBorder)

                        } else {
                            SecureField("Admin demo code (2468)", text: $code)
                                .textFieldStyle(.roundedBorder)
                        }
                    }

                    Button {
                        if role == .patient {
                            guard !name.trimmingCharacters(in: .whitespaces).isEmpty,
                                  phone.filter(\.isNumber).count == 10 else {
                                showError = true
                                return
                            }

                            onEnter(.patient, name, "")

                        } else if role == .doctor {
                            guard !doctorID.isEmpty, code == "1234" else {
                                showError = true
                                return
                            }

                            onEnter(.doctor, "", doctorID)

                        } else {
                            guard code == "2468" else {
                                showError = true
                                return
                            }

                            onEnter(.admin, "", "")
                        }
                    } label: {
                        Text("Continue")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.blue, in: RoundedRectangle(cornerRadius: 14))
                            .foregroundStyle(.white)
                    }

                    Text("Offline demo mode • Local data on this device")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(24)
            }
            .alert("Check your details", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Enter the required details or use the demo access code.")
            }
        }
    }
}

// MARK: - PATIENT HOME

struct PatientHomeView: View {
    let patientName: String
    let onLogout: () -> Void

    @Query(sort: \Doctor.name) private var doctors: [Doctor]
    @State private var search = ""
    @State private var specialty = "All"

    private var specialties: [String] {
        ["All"] + Array(Set(doctors.map(\.specialty))).sorted()
    }

    private var filtered: [Doctor] {
        doctors.filter { doctor in
            (specialty == "All" || doctor.specialty == specialty) &&
            (search.isEmpty ||
             doctor.name.localizedCaseInsensitiveContains(search) ||
             doctor.specialty.localizedCaseInsensitiveContains(search))
        }
    }

    var body: some View {
        TabView {
            NavigationStack {
                List {
                    Section {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Hello, \(patientName)")
                                .font(.title2.bold())

                            Text("Find the right doctor for your care.")
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 6)

                        TextField("Search doctors or specialties", text: $search)

                        Picker("Specialty", selection: $specialty) {
                            ForEach(specialties, id: \.self) { item in
                                Text(item)
                            }
                        }
                    }

                    Section("Available doctors") {
                        ForEach(filtered) { doctor in
                            NavigationLink {
                                BookingScreen(
                                    doctor: doctor,
                                    patientName: patientName
                                )
                            } label: {
                                DoctorRow(doctor: doctor)
                            }
                        }
                    }
                }
                .navigationTitle("Find a Doctor")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Log out", action: onLogout)
                    }
                }
            }
            .tabItem {
                Label("Doctors", systemImage: "stethoscope")
            }

            NavigationStack {
                PatientHistoryView(patientName: patientName)
                    .navigationTitle("My Appointments")
            }
            .tabItem {
                Label("My History", systemImage: "calendar")
            }
        }
        .tint(.blue)
    }
}

// MARK: - DOCTOR ROW

struct DoctorRow: View {
    let doctor: Doctor

    var body: some View {
        HStack(spacing: 13) {
            Image(systemName: doctor.symbol)
                .font(.title2)
                .foregroundStyle(.blue)
                .frame(width: 48, height: 48)
                .background(.blue.opacity(0.1), in: RoundedRectangle(cornerRadius: 13))

            VStack(alignment: .leading, spacing: 4) {
                Text(doctor.name)
                    .font(.headline)

                Text(doctor.specialty)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text("\(doctor.durationMinutes)-minute consultation")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 5)
    }
}

// MARK: - BOOKING SCREEN

struct BookingScreen: View {
    let doctor: Doctor
    let patientName: String

    @Environment(\.modelContext) private var context
    @Query private var appointments: [Appointment]
    @Query private var blocks: [BlockedTime]
    @Query private var doctors: [Doctor]

    @State private var date = Calendar.current.date(
        byAdding: .day,
        value: 1,
        to: Calendar.current.startOfDay(for: .now)
    )!

    @State private var selected: Date?
    @State private var phone = ""
    @State private var showAlert = false
    @State private var alertText = ""

    private let calendar = Calendar.current

    private var minimumDate: Date {
        calendar.date(
            byAdding: .day,
            value: 1,
            to: calendar.startOfDay(for: .now)
        )!
    }

    private var slots: [Date] {
        var result: [Date] = []

        let sessions = [
            (9, 0, 12, 30),
            (13, 30, 17, 0)
        ]

        for session in sessions {
            guard let start = calendar.date(
                bySettingHour: session.0,
                minute: session.1,
                second: 0,
                of: date
            ),
            let end = calendar.date(
                bySettingHour: session.2,
                minute: session.3,
                second: 0,
                of: date
            ) else {
                continue
            }

            var cursor = start

            while cursor.addingTimeInterval(
                TimeInterval(doctor.durationMinutes * 60)
            ) <= end {
                result.append(cursor)

                cursor = cursor.addingTimeInterval(
                    TimeInterval(doctor.durationMinutes * 60)
                )
            }
        }

        return result
    }

    // MARK: CHECK ALL BOOKING CONFLICTS

    private func isUnavailable(_ slot: Date) -> Bool {
        let appointmentEnd = slot.addingTimeInterval(
            TimeInterval(doctor.durationMinutes * 60)
        )

        // Check whether this doctor already has an overlapping appointment.
        let doctorConflict = appointments.contains { appointment in
            guard appointment.doctorID == doctor.id,
                  appointment.status == "Upcoming" else {
                return false
            }

            let existingDuration = doctors.first {
                $0.id == appointment.doctorID
            }?.durationMinutes ?? 30

            let existingEnd = appointment.appointmentDate.addingTimeInterval(
                TimeInterval(existingDuration * 60)
            )

            return appointment.appointmentDate < appointmentEnd &&
                   existingEnd > slot
        }

        // Check whether this patient has an appointment with ANY doctor
        // during the requested time.
        let patientConflict = appointments.contains { appointment in
            guard appointment.patientPhone.filter(\.isNumber) == phone.filter(\.isNumber),
                  appointment.status == "Upcoming" else {
                return false
            }

            let existingDuration = doctors.first {
                $0.id == appointment.doctorID
            }?.durationMinutes ?? 30

            let existingEnd = appointment.appointmentDate.addingTimeInterval(
                TimeInterval(existingDuration * 60)
            )

            return appointment.appointmentDate < appointmentEnd &&
                   existingEnd > slot
        }

        // Check the selected doctor's blocked periods.
        let blocked = blocks.contains { block in
            block.doctorID == doctor.id &&
            block.startDate < appointmentEnd &&
            block.endDate > slot
        }

        return doctorConflict || patientConflict || blocked
    }

    private var selectedSlotIsUnavailable: Bool {
        guard let selected else {
            return false
        }

        return isUnavailable(selected)
    }

    var body: some View {
        Form {
            Section("Doctor") {
                DoctorRow(doctor: doctor)
            }

            Section("Choose date") {
                DatePicker(
                    "Appointment date",
                    selection: $date,
                    in: minimumDate...,
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .onChange(of: date) { _, _ in
                    selected = nil
                }

                Text("Appointments start tomorrow.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Available time slots") {
                LazyVGrid(
                    columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ],
                    spacing: 9
                ) {
                    ForEach(slots, id: \.self) { slot in
                        let unavailable = isUnavailable(slot)
                        let isSelected = selected == slot

                        let backgroundColor: Color =
                            unavailable
                            ? Color.gray.opacity(0.18)
                            : (isSelected ? .blue : Color.blue.opacity(0.1))

                        let foregroundColor: Color =
                            unavailable
                            ? .gray
                            : (isSelected ? .white : .blue)

                        Button {
                            if !unavailable {
                                selected = slot
                            }
                        } label: {
                            Text(
                                slot.formatted(
                                    date: .omitted,
                                    time: .shortened
                                )
                            )
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                backgroundColor,
                                in: RoundedRectangle(cornerRadius: 10)
                            )
                            .foregroundStyle(foregroundColor)
                        }
                        .disabled(unavailable)
                        .buttonStyle(.plain)
                    }
                }

                Text("Grey slots are unavailable because the doctor is busy, the doctor is blocked, or you already have another appointment.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Patient details") {
                Text(patientName)

                TextField("10-digit phone number", text: $phone)
                    .keyboardType(.numberPad)
            }

            Section {
                Button("Confirm appointment") {
                    book()
                }
                .frame(maxWidth: .infinity)
                .disabled(
                    selected == nil ||
                    phone.filter(\.isNumber).count != 10 ||
                    selectedSlotIsUnavailable
                )
            }
        }
        .navigationTitle("Book Appointment")
        .alert("SlotWise", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertText)
        }
    }

    // MARK: CONFIRM BOOKING

    private func book() {
        guard let slot = selected else {
            return
        }

        // Recheck immediately before saving.
        guard !isUnavailable(slot) else {
            alertText = "You already have an appointment during this time, or this slot is no longer available. Please choose another time."
            showAlert = true
            selected = nil
            return
        }

        let appointment = Appointment(
            doctor: doctor,
            patientName: patientName,
            patientPhone: phone,
            date: slot
        )

        context.insert(appointment)

        do {
            try context.save()

            alertText = "Your appointment is confirmed for \(slot.formatted(date: .abbreviated, time: .shortened))."

            selected = nil
            showAlert = true
        } catch {
            context.rollback()
            alertText = "Unable to save. Please try again."
            showAlert = true
        }
    }
}

// MARK: - PATIENT HISTORY

struct PatientHistoryView: View {
    let patientName: String

    @Query(sort: \Appointment.appointmentDate)
    private var appointments: [Appointment]

    @Environment(\.modelContext) private var context

    private var mine: [Appointment] {
        appointments.filter {
            $0.patientName == patientName
        }
    }

    var body: some View {
        List {
            if mine.isEmpty {
                ContentUnavailableView(
                    "No appointments yet",
                    systemImage: "calendar.badge.clock",
                    description: Text("Your bookings will appear here.")
                )
            } else {
                ForEach(mine) { appointment in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(appointment.doctorName)
                                .font(.headline)

                            Spacer()

                            Text(appointment.status)
                                .font(.caption.bold())
                                .foregroundStyle(
                                    appointment.status == "Upcoming"
                                    ? .green
                                    : .secondary
                                )
                        }

                        Text(appointment.specialty)
                            .foregroundStyle(.secondary)

                        Label(
                            appointment.appointmentDate.formatted(
                                date: .long,
                                time: .shortened
                            ),
                            systemImage: "calendar"
                        )

                        if appointment.status == "Upcoming" {
                            Button(
                                "Cancel appointment",
                                role: .destructive
                            ) {
                                appointment.status = "Cancelled"
                                try? context.save()
                            }
                        }
                    }
                    .padding(.vertical, 5)
                }
            }
        }
    }
}

// MARK: - DOCTOR HOME

struct DoctorHomeView: View {
    let doctorID: String
    let onLogout: () -> Void

    @Query private var doctors: [Doctor]

    @Query(sort: \Appointment.appointmentDate)
    private var appointments: [Appointment]

    @Query private var blocks: [BlockedTime]

    @Environment(\.modelContext) private var context

    @State private var showBlock = false

    private var doctor: Doctor? {
        doctors.first { $0.id == doctorID }
    }

    private var mine: [Appointment] {
        appointments.filter {
            $0.doctorID == doctorID &&
            $0.status == "Upcoming"
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Your schedule") {
                    Text("Upcoming appointments: \(mine.count)")
                        .font(.headline)

                    ForEach(mine) { appointment in
                        VStack(alignment: .leading, spacing: 5) {
                            Text(appointment.patientName)
                                .font(.headline)

                            Text(
                                appointment.appointmentDate.formatted(
                                    date: .long,
                                    time: .shortened
                                )
                            )

                            Text(appointment.patientPhone)
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Button("Mark completed") {
                                appointment.status = "Completed"
                                try? context.save()
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section("Blocked periods") {
                    ForEach(
                        blocks.filter { $0.doctorID == doctorID }
                    ) { block in
                        VStack(alignment: .leading) {
                            Text(block.reason)
                                .font(.headline)

                            Text(
                                "\(block.startDate.formatted(date: .abbreviated, time: .shortened)) – \(block.endDate.formatted(date: .omitted, time: .shortened))"
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }
                    }

                    Button {
                        showBlock = true
                    } label: {
                        Label(
                            "Block operation / unavailable time",
                            systemImage: "calendar.badge.exclamationmark"
                        )
                    }
                }
            }
            .navigationTitle(doctor?.name ?? "Doctor")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Log out", action: onLogout)
                }
            }
            .sheet(isPresented: $showBlock) {
                if let doctor {
                    BlockTimeSheet(doctor: doctor)
                }
            }
        }
    }
}

// MARK: - BLOCK TIME

struct BlockTimeSheet: View {
    let doctor: Doctor

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var start = Calendar.current.date(
        byAdding: .day,
        value: 1,
        to: Calendar.current.startOfDay(for: .now)
    )!

    @State private var end = Calendar.current.date(
        byAdding: .hour,
        value: 1,
        to: Calendar.current.date(
            byAdding: .day,
            value: 1,
            to: Calendar.current.startOfDay(for: .now)
        )!
    )!

    @State private var reason = "Operation"

    var body: some View {
        NavigationStack {
            Form {
                Picker("Reason", selection: $reason) {
                    ForEach(
                        [
                            "Operation",
                            "Emergency",
                            "Personal",
                            "Hospital duty",
                            "Leave"
                        ],
                        id: \.self
                    ) { item in
                        Text(item)
                    }
                }

                DatePicker(
                    "Start",
                    selection: $start,
                    in: Date.now...
                )

                DatePicker(
                    "End",
                    selection: $end,
                    in: start...
                )

                Button("Save blocked time") {
                    guard end > start else {
                        return
                    }

                    context.insert(
                        BlockedTime(
                            doctor: doctor,
                            startDate: start,
                            endDate: end,
                            reason: reason
                        )
                    )

                    try? context.save()
                    dismiss()
                }
                .disabled(end <= start)
            }
            .navigationTitle("Block availability")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - ADMIN HOME

struct AdminHomeView: View {
    let onLogout: () -> Void

    @Query private var doctors: [Doctor]
    @Query private var appointments: [Appointment]
    @Query private var blocks: [BlockedTime]

    @State private var showAddDoctor = false

    var body: some View {
        NavigationStack {
            List {
                Section("Hospital overview") {
                    metric("Doctors", doctors.count, "stethoscope")

                    metric(
                        "Total appointments",
                        appointments.count,
                        "calendar"
                    )

                    metric(
                        "Upcoming",
                        appointments.filter {
                            $0.status == "Upcoming"
                        }.count,
                        "clock"
                    )

                    metric(
                        "Cancelled",
                        appointments.filter {
                            $0.status == "Cancelled"
                        }.count,
                        "xmark.circle"
                    )

                    metric(
                        "Blocked periods",
                        blocks.count,
                        "calendar.badge.exclamationmark"
                    )
                }

                Section("Manage doctors") {
                    ForEach(doctors) { doctor in
                        DoctorRow(doctor: doctor)
                    }

                    Button {
                        showAddDoctor = true
                    } label: {
                        Label(
                            "Add doctor",
                            systemImage: "plus.circle.fill"
                        )
                    }
                }

                Section("All appointments") {
                    ForEach(
                        appointments.sorted {
                            $0.appointmentDate < $1.appointmentDate
                        }
                    ) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.patientName)
                                .font(.headline)

                            Text("\(item.doctorName) • \(item.specialty)")

                            Text(
                                item.appointmentDate.formatted(
                                    date: .abbreviated,
                                    time: .shortened
                                )
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)

                            Text(item.status)
                                .font(.caption.bold())
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Admin Dashboard")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Log out", action: onLogout)
                }
            }
            .sheet(isPresented: $showAddDoctor) {
                AddDoctorSheet()
            }
        }
    }

    private func metric(
        _ title: String,
        _ value: Int,
        _ symbol: String
    ) -> some View {
        HStack {
            Label(title, systemImage: symbol)

            Spacer()

            Text("\(value)")
                .font(.title3.bold())
                .foregroundStyle(.blue)
        }
    }
}

// MARK: - ADD DOCTOR

struct AddDoctorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var name = ""
    @State private var specialty = "General Physician"
    @State private var department = "General Medicine"

    private let options = [
        "General Physician",
        "Cardiologist",
        "Dermatologist",
        "Pediatrician",
        "Orthopedic",
        "Neurologist",
        "Gynecologist",
        "ENT Specialist",
        "Ophthalmologist",
        "Dentist",
        "Psychiatrist",
        "Gastroenterologist",
        "Pulmonologist",
        "Urologist"
    ]

    var body: some View {
        NavigationStack {
            Form {
                TextField("Doctor name", text: $name)

                Picker("Specialty", selection: $specialty) {
                    ForEach(options, id: \.self) { item in
                        Text(item)
                    }
                }

                TextField("Department", text: $department)

                Button("Add doctor") {
                    let isGP = specialty == "General Physician"

                    let doctor = Doctor(
                        id: UUID().uuidString,
                        name: name,
                        specialty: specialty,
                        department: department,
                        symbol: "stethoscope",
                        durationMinutes: isGP ? 15 : 30
                    )

                    context.insert(doctor)
                    try? context.save()
                    dismiss()
                }
                .disabled(
                    name.trimmingCharacters(in: .whitespaces).isEmpty ||
                    department.trimmingCharacters(in: .whitespaces).isEmpty
                )
            }
            .navigationTitle("New doctor")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

