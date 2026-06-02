class Appointment {
  final String id;
  final String doctorName;
  final String specialty;
  final String date;
  final String time;
  final String status;
  final String userId;
  final String userName;

  Appointment({
    required this.id,
    required this.doctorName,
    required this.specialty,
    required this.date,
    required this.time,
    required this.status,
    required this.userId,
    required this.userName,
  });

  factory Appointment.fromMap(String id, Map<String, dynamic> data) =>
      Appointment(
        id: id,
        doctorName: data['doctorName'] ?? '',
        specialty: data['specialty'] ?? '',
        date: data['date'] ?? '',
        time: data['time'] ?? '',
        status: data['status'] ?? 'Pending',
        userId: data['userId'] ?? '',
        userName: data['userName'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'doctorName': doctorName,
        'specialty': specialty,
        'date': date,
        'time': time,
        'status': status,
        'userId': userId,
        'userName': userName,
      };
}
