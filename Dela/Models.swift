import Foundation

// Модели — те же поля, что отдаёт infra/tasks-api/api.mjs (как в Android-версии).
struct Task: Identifiable, Hashable {
    let id: Int
    var title: String
    var sphere: String
    var label: String
    var due: String?
    var time: String?
    var notes: String = ""
}

struct NowData {
    var today: String
    var tasks: [Task]
    var doneToday: Int
}

// Пробная версия: вымышленные дела, без сервера.
enum Demo {
    static func ymd(_ days: Int) -> String {
        let d = Calendar.current.date(byAdding: .day, value: days, to: Date())!
        let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd"
        return f.string(from: d)
    }
    static func now() -> NowData {
        NowData(today: ymd(0), tasks: [
            Task(id: 1, title: "Забрать посылку", sphere: "Дом", label: "Дом", due: ymd(0), time: "18:00"),
            Task(id: 2, title: "Записаться к стоматологу", sphere: "Здоровье", label: "Здоровье", due: ymd(0)),
            Task(id: 3, title: "Купить корм коту", sphere: "От мужа", label: "От мужа", due: ymd(0), time: "20:00"),
            Task(id: 4, title: "Отправить отчёт", sphere: "Работа", label: "Работа", due: ymd(-1)),
            Task(id: 5, title: "Подарок маме", sphere: "Личное", label: "Личное", due: nil),
            Task(id: 6, title: "Разобрать шкаф", sphere: "Дом", label: "Дом", due: nil)
        ], doneToday: 2)
    }
}
