import Foundation

/// Real responses captured from the backend, trimmed.
enum Fixtures {
    static let skyItem = """
    {"id":"35b3c02d-a97e-4c56-a77f-6cea72c474f0","slug":"crescent-moon","name":"Crescent Moon",
     "image_url":"http://localhost:3000/static/sky/crescent-moon.png"}
    """

    static let user = """
    {"id":"8da09558-c302-49e4-aec9-711a89a4eec2","email":"demo@sleepwell.app","name":"Demo Dreamer",
     "birth_year":2003,"sleep_goal_minutes":480,"bedtime_minutes":1380,"wake_minutes":420,
     "timezone":"Asia/Almaty","coins":9591,"current_streak":5,"best_streak":7,"total_sleep_minutes":11804,
     "active_sky_item":\(skyItem),"onboarded":true,"created_at":"2026-12-09T11:57:06.547Z"}
    """

    static let session = """
    {"id":"ecf36ddc-a0be-4a09-bafc-a2b3765f5019","started_at":"2026-12-07T17:54:00.000Z",
     "ended_at":"2026-12-08T02:03:00.000Z","duration_minutes":489,"night_date":"2026-12-07",
     "stage":"BRIGHT","coins_earned":500,"sky_item":\(skyItem)}
    """

    static let sky = """
    {"range":"week","range_start":"2026-12-07","range_end":"2026-12-13","nights":[\(session)],
     "stats":{"nights":1,"bright":1,"coins_earned":500}}
    """

    static let nightDetail = """
    {"id":"ecf36ddc-a0be-4a09-bafc-a2b3765f5019","started_at":"2026-12-07T17:54:00.000Z",
     "ended_at":"2026-12-08T02:03:00.000Z","duration_minutes":489,"night_date":"2026-12-07",
     "stage":"BRIGHT","coins_earned":500,"sky_item":\(skyItem),"goal_minutes":480,
     "sky_item_description":"A calm moon for steady, regular nights."}
    """

    static let shop = """
    {"coins":2000,"items":[
     {"id":"a","slug":"star","name":"Star","image_url":null,"description":"d","price":0,"owned":true,"active":true},
     {"id":"b","slug":"crescent-moon","name":"Crescent Moon","image_url":null,"description":"d","price":0,"owned":true,"active":false},
     {"id":"c","slug":"full-moon","name":"Full Moon","image_url":null,"description":"d","price":1500,"owned":false,"active":false},
     {"id":"d","slug":"comet","name":"Comet","image_url":null,"description":"d","price":3000,"owned":false,"active":false}]}
    """

    static let finish = """
    {"session":\(session),"reward":{"stage":"BRIGHT","coins":500},
     "streak":{"current":6,"best":7,"extended":true},"coins":10091}
    """
}
