# Serv5 Hub — توثيق الـ APIs (المهام، الحضور والانصراف، وأهلية الخروج)
# Tasks & Attendance API Specification (v1.0)

> هذا التوثيق موجه لفريق تطوير الموبايل (Flutter/iOS/Android) وفريق الواجهات الأمامية. يغطي مواصفات ومخرجات واجهات برمجة التطبيقات الخاصة بنظام المهام (Tasks)، الحضور والانصراف (Attendance)، فحص أهلية الانصراف (Checkout Policy Enforcement)، وسجل الأيام والغيابات.

---

## 1. القواعد العامة للـ API (General Conventions)

- **Base URL:** `/api/v1`
- **Authentication:** `Authorization: Bearer {token}`
- **Headers المطلوبة:**
  ```http
  Accept: application/json
  Content-Type: application/json
  Accept-Language: ar | en
  ```
- **المنطقة الزمنية (Timezone):** `Africa/Cairo` (`UTC+2` / `+02:00`). جميع حسابات أوقات العمل تعتمد على ساعة السيرفر فقط.
- **تنسيق التواريخ والوقت:** ISO-8601 شاملاً الإزاحة الزمنية (Timezone Offset)، مثل: `2026-11-18T09:00:00+02:00`.
- **هيكل الاستجابة القياسي (Standard Response Envelope):**
  ```json
  {
    "success": true,
    "message": "...",
    "data": {},
    "meta": {}
  }
  ```
- **هيكل أخطاء قواعد الأعمال (Business Logic Error Envelope):**
  ```json
  {
    "success": false,
    "message": "...",
    "error": {
      "code": "ERROR_CODE_STRING",
      "details": {}
    }
  }
  ```

---

## 2. إدارة المهام (Tasks APIs)

### 2.1 عرض قائمة المهام (List Tasks)
* جلب المهام المسندة إلى الموظف المصادق عليه مع دعم الفلاتر والبحث والترقيم.

- **Endpoint:** `GET /api/v1/tasks`
- **Query Parameters:**
  - `status`: `all` | `pending` | `in_progress` | `completed` (الافتراضي: `all`)
  - `priority`: `all` | `low` | `medium` | `high` (الافتراضي: `all`)
  - `search`: اختياري، يبحث في العنوان والوصف.
  - `page`: رقم الصفحة (الافتراضي: `1`).
  - `per_page`: عدد العناصر لكل صفحة (الافتراضي: `15`).

**مثال للطلب:**
```http
GET /api/v1/tasks?status=in_progress&priority=high&page=1&per_page=15
```

**مثال للاستجابة الناجحة (`200 OK`):**
```json
{
  "success": true,
  "message": "Tasks retrieved successfully.",
  "data": [
    {
      "id": 1,
      "uuid": "7a35e8d3-5cf9-482a-bc9e-8c381c8189c4",
      "title": "إعداد تقرير كشوف المرتبات الشهري",
      "description": "تحديث ومراجعة كشف الرواتب لشهر مايو.",
      "team": "Finance operations",
      "due_at": "2026-11-18T16:00:00+02:00",
      "priority": "high",
      "status": "in_progress",
      "progress": 0.65,
      "assigned_by": {
        "id": 7,
        "name": "Noura Al-Qahtani"
      },
      "assigned_to": {
        "id": 2,
        "name": "Omar Khaled"
      },
      "created_at": "2026-11-17T09:00:00+02:00",
      "started_at": "2026-11-18T09:20:00+02:00",
      "completed_at": null
    }
  ],
  "meta": {
    "pagination": {
      "current_page": 1,
      "last_page": 1,
      "per_page": 15,
      "total": 1
    }
  }
}
```

> [!NOTE]
> الحقل `progress` قيمته رقمية عشرية تتراوح بين `0.0` و `1.0` (لتلائم مباشرة مكون شريط التقدم في فلاتر / الموبايل).

---

### 2.2 تفاصيل المهمة (Get Task Details)
* جلب كافة بيانات المهمة مع قائمة المسند إليهم وسجل التحديثات.

- **Endpoint:** `GET /api/v1/tasks/{task_id}`

**مثال للاستجابة الناجحة (`200 OK`):**
```json
{
  "success": true,
  "message": "Task details retrieved successfully.",
  "data": {
    "id": 1,
    "uuid": "7a35e8d3-5cf9-482a-bc9e-8c381c8189c4",
    "title": "إعداد تقرير كشوف المرتبات الشهري",
    "description": "تحديث ومراجعة كشف الرواتب لشهر مايو.",
    "team": "Finance operations",
    "due_at": "2026-11-18T16:00:00+02:00",
    "priority": "high",
    "status": "in_progress",
    "progress": 0.65,
    "assigned_by": {
      "id": 7,
      "name": "Noura Al-Qahtani"
    },
    "assigned_to": {
      "id": 2,
      "name": "Omar Khaled"
    },
    "assignees": [
      {
        "id": 2,
        "name": "Omar Khaled",
        "assigned_at": "2026-11-17T09:00:00+02:00"
      }
    ],
    "created_at": "2026-11-17T09:00:00+02:00",
    "started_at": "2026-11-18T09:20:00+02:00",
    "completed_at": null
  }
}
```

---

### 2.3 إنشاء مهمة جديدة (Create Task)
* إنشاء مهمة وتعيينها لموظف أو فريق.

- **Endpoint:** `POST /api/v1/tasks`
- **Request Body:**
```json
{
  "title": "مراجعة عقود الموردين الجدد",
  "description": "التأكد من التوقيعات ومطابقة الشروط القانونية.",
  "team": "Legal Operations",
  "due_at": "2026-11-20T17:00:00+02:00",
  "priority": "medium",
  "assigned_to_id": 2
}
```

- **قواعد الإدخال (Validation Rules):**
  - `title`: إجباري، نص (بحد أقصى 255 حرف).
  - `description`: اختياري، نص.
  - `team`: اختياري، نص (بحد أقصى 100 حرف).
  - `due_at` أو `due_date`: إجباري، تاريخ ووقت صالح (`date_format:Y-m-d H:i:s` أو ISO-8601).
  - `priority`: إجباري، إحدى القيم: `low` | `medium` | `high` | `urgent`.
  - `assigned_to_id`: اختياري (أو `assignee_ids`: مصفوفة أرقام موظفين).

**الاستجابة الناجحة (`201 Created`):**
* يعين السيرفر تلقائياً `status = "pending"` و `progress = 0.0` و `assigned_by` من هوية المستخدم المسجل.

---

### 2.4 تحديث حالة المهمة (Update Task Status)
* تغيير حالة المهمة والتنقل بين دورات الحياة: `pending` $\rightarrow$ `in_progress` $\rightarrow$ `completed`.

- **Endpoint:** `PATCH /api/v1/tasks/{task_id}/status`
- **Request Body:**
```json
{
  "status": "completed"
}
```

**سلوك السيرفر التلقائي للوقت والتقدم:**
1. عند الانتقال إلى `in_progress`:
   - يتم تسجيل `started_at` بساعة السيرفر الحالية إذا كان فارغاً.
   - يتم تحديث `progress` إلى قيمة مبدئية `0.25` إذا كان `0`.
2. عند الانتقال إلى `completed`:
   - يتم تسجيل `completed_at` بساعة السيرفر.
   - يتم رفع `progress` تلقائياً إلى `1.0`.
3. عند إعادة فتح مهمة مكتملة إلى `in_progress`:
   - يتم تصفير `completed_at = null` والاحتفاظ بـ `started_at` وتعيين `progress = 0.5`.

**مثال للاستجابة الناجحة (`200 OK`):**
```json
{
  "success": true,
  "message": "Task status updated successfully.",
  "data": {
    "id": 1,
    "status": "completed",
    "progress": 1.0,
    "started_at": "2026-11-18T09:20:00+02:00",
    "completed_at": "2026-11-18T14:15:00+02:00"
  }
}
```

---

## 3. الحضور والانصراف وسياسة الخروج (Attendance & Checkout Policy)

### 3.1 قاعدة الأهلية للانصراف (Server-Side Checkout Rules)
1. **القاعدة العامة (8 ساعات كاملة):**
   - الموظف غير مؤهل لتسجيل الخروج إلا بعد مضي **8 ساعات كاملة (480 دقيقة)** من وقت الحضور الفعلي `check_in_time`.
2. **استثناء الاستئذان المعتمد لنفس اليوم (Approved Permission):**
   - إذا كان للموظف طلب استئذان معتمد لنفس اليوم (`status: approved`، ونوع الطلب استئذان ساعي `request_type = 'permission'`)، يصبح الانصراف متاحاً بدءاً من وقت بداية الاستئذان `start_time` دون اشتراط إكمال 8 ساعات.

---

### 3.2 فحص حضور اليوم والعداد والأهلية (Get Today Attendance)
* تُستدعى عند فتح الشاشة الرئيسية لعرض عداد ساعات العمل المباشر وتفاصيل البطاقات.

- **Endpoint:** `GET /api/v1/attendance/today`

**مثال للاستجابة الناجحة (`200 OK`):**
```json
{
  "success": true,
  "message": "Attendance record retrieved successfully.",
  "data": {
    "id": 105,
    "uuid": "4c94b7a0-bf8c-4a34-8c88-e2eb70c8fca1",
    "employee_id": 2,
    "employee_name": "Omar Khaled",
    "employee_code": "EMP-0012",
    "date": "2026-11-18",
    "time": "09:07 AM",
    "check_in": "09:07 AM",
    "check_out": null,
    "check_in_time": "2026-11-18T09:07:00+02:00",
    "check_out_time": null,
    "status": "in_progress",
    "status_label": "قيد التنفيذ",
    "status_color": "#3B82F6",
    "status_bg": "#DBEAFE",

    "can_check_out": false,
    "checkout_reason": "minimum_work_duration_not_completed",
    "regular_checkout_at": "2026-11-18T17:07:00+02:00",
    "checkout_eligible_at": "2026-11-18T17:07:00+02:00",
    "approved_permission": null,

    "working_card": {
      "is_working_now": true,
      "timer_start": "2026-11-18T09:07:00+02:00",
      "elapsed_seconds": 13338,
      "formatted_elapsed": "03:42:18",
      "minimum_work_duration_minutes": 480,
      "regular_checkout_at": "2026-11-18T17:07:00+02:00",
      "checkout_eligible_at": "2026-11-18T17:07:00+02:00",
      "can_check_out": false,
      "checkout_reason": "minimum_work_duration_not_completed",
      "remaining_seconds": 15462,
      "approved_permission": null
    },

    "attendance_details": {
      "schedule": "Flexible hours",
      "schedule_en": "Flexible hours",
      "schedule_ar": "ساعات عمل مرنة",
      "actual_check_in": "09:07 AM",
      "actual_check_out": "After Check Out",
      "attendance_status": "In progress",
      "attendance_status_key": "in_progress"
    }
  }
}
```

#### جدول قيم `checkout_reason`:
| القيمة | المعنى | حالة `can_check_out` |
| :--- | :--- | :--- |
| `not_checked_in` | الموظف لم يسجل حضوره اليوم بعد | `false` |
| `already_checked_out` | تم تسجيل الانصراف مسبقاً لهذا اليوم | `false` |
| `minimum_work_duration_not_completed` | لم يكمل 8 ساعات ولا يوجد استئذان موافق عليه | `false` |
| `available_after_minimum_duration` | أكمل 8 ساعات عمل كاملة فأكثر | `true` |
| `approved_permission` | سمح له بالانصراف بموجب إذن خروج معتمد | `true` |

---

### 3.3 تسجيل الانصراف (Check Out)
- **Endpoint:** `POST /api/v1/attendance/check-out`
- **Request Body:**
```json
{
  "device_id": "DEV-IPHONE-15-PRO-MAX",
  "latitude": 30.0444,
  "longitude": 31.2357
}
```

#### الاستجابة في حالة الانصراف غير المسموح به (`422 Unprocessable Entity`):
```json
{
  "success": false,
  "message": "لا يمكنك تسجيل الانصراف قبل استكمال 8 ساعات عمل أو حلول موعد الاستئذان المعتمد.",
  "error": {
    "code": "MINIMUM_WORK_DURATION_NOT_COMPLETED",
    "details": {
      "checkout_reason": "minimum_work_duration_not_completed",
      "checkout_eligible_at": "2026-11-18T17:07:00+02:00",
      "remaining_seconds": 15462
    }
  }
}
```

#### الاستجابة الناجحة عند الأهلية (`200 OK`):
```json
{
  "success": true,
  "message": "تم تسجيل الانصراف بنجاح.",
  "data": {
    "id": 105,
    "check_in": "09:07 AM",
    "check_out": "05:08 PM",
    "check_out_time": "2026-11-18T17:08:12+02:00",
    "work_hours": 8.02,
    "work_minutes": 481,
    "status": "present",
    "status_label": "حاضر"
  }
}
```

---

### 3.4 سجل الأيام السابقة (Attendance History Timeline)
* يغذي تبويب **History** في شاشة تفاصيل الحضور، ويعرض كل يوم بحالته ومدته وتوقيته.

- **Endpoint:** `GET /api/v1/attendance/history`
- **Query Parameters:**
  - `month`: اختياري، بصيغة `YYYY-MM` (مثال: `2024-05`).
  - `from` و `to`: اختياري، فلترة بنطاق تواريخ محدد (`YYYY-MM-DD`).
  - `status`: اختياري، `all` | `present` | `late` | `absent` | `permission` | `leave`.

**مثال للاستجابة الناجحة (`200 OK`):**
```json
{
  "success": true,
  "message": "Attendance history retrieved successfully.",
  "data": {
    "summary": {
      "total_days": 13,
      "present_days": 9,
      "late_days": 1,
      "absent_days": 0,
      "permission_days": 1,
      "leave_days": 0,
      "weekend_days": 2,
      "total_work_hours": 72.5
    },
    "records": [
      {
        "id": 101,
        "uuid": "4c94b7a0-bf8c-4a34-8c88-e2eb70c8fca1",
        "date": "2024-05-13",
        "day_name": "الإثنين",
        "day_date_label": "Monday, 13 May",
        "time_range": "08:58 AM - 05:02 PM",
        "duration_label": "8h 04m",
        "status": "present",
        "status_label": "Present",
        "status_color": "#10B981",
        "status_bg": "#D1FAE5",
        "is_off": false
      },
      {
        "id": null,
        "uuid": null,
        "date": "2024-05-12",
        "day_name": "الأحد",
        "day_date_label": "Sunday, 12 May",
        "time_range": "Weekend",
        "duration_label": "—",
        "status": "weekend",
        "status_label": "Off",
        "status_color": "#9CA3AF",
        "status_bg": "#F3F4F6",
        "is_off": true
      },
      {
        "id": null,
        "uuid": null,
        "date": "2024-05-11",
        "day_name": "السبت",
        "day_date_label": "Saturday, 11 May",
        "time_range": "Weekend",
        "duration_label": "—",
        "status": "weekend",
        "status_label": "Off",
        "status_color": "#9CA3AF",
        "status_bg": "#F3F4F6",
        "is_off": true
      }
    ]
  }
}
```

---

## 4. تقرير غيابات موظفي الشركة (Company Absences API)

* موجه لشاشات الإدارة والـ HR لمتابعة أيام الغياب غير المبررة لجميع موظفي الشركة.
* محمي بالصلاحيات: متاح فقط لأدوار `admin` و `hr` و `super_admin`. (الموظف العادي يستقبل `403 Forbidden`).
* محصور بنطاق شركة المستخدم (`company_id`).
* يستثني تلقائياً: عطلات نهاية الأسبوع (الجمعة/السبت)، الإجازات المعتمدة، الأذونات المعتمدة، وتواريخ ما قبل تاريخ بداية عمل الموظف.

- **Endpoint:** `GET /api/v1/attendance/absences`
- **Query Parameters:**
  - `from_date`: تاريخ البداية `YYYY-MM-DD` (الافتراضي: أول الشهر الحالي).
  - `to_date`: تاريخ النهاية `YYYY-MM-DD` (الافتراضي: اليوم الحالي).
  - `employee_id`: اختياري، لتصفية الغيابات لموظف معين.
  - `branch_id`: اختياري، لتصفية الغيابات لفرع معين.
  - `page`: رقم الصفحة.
  - `per_page`: عدد السجلات بالصفحة (الافتراضي: `20`).

**مثال للاستجابة الناجحة (`200 OK`):**
```json
{
  "success": true,
  "message": "Absences retrieved successfully.",
  "data": [
    {
      "date": "2026-11-16",
      "day_name": "الإثنين",
      "employee": {
        "id": 5,
        "uuid": "14f3b7a0-af8c-4a34-8c88-e2eb70c8fc02",
        "name": "أحمد محمود",
        "employee_code": "EMP-0045",
        "email": "ahmed.m@serv5.com",
        "branch": {
          "id": 1,
          "name": "فرع الرياض"
        }
      },
      "status": "absent",
      "status_label": "غائب",
      "status_color": "#EF4444",
      "status_bg": "#FEE2E2",
      "reason": "غياب غير مسجل وبدون إذن"
    }
  ],
  "meta": {
    "total_absences": 1,
    "from_date": "2026-11-01",
    "to_date": "2026-11-18",
    "pagination": {
      "current_page": 1,
      "last_page": 1,
      "per_page": 20,
      "total": 1
    }
  }
}
```

---

## 5. خريطة مطابقة شاشات تطبيق الموبايل (UI Mapping Guide)

```
[الشاشة الرئيسية - Home]
 ├── العداد الحي (Working Now)      <--- data.working_card.formatted_elapsed / elapsed_seconds
 ├── موعد وتفاصيل الحضور (Check In) <--- data.attendance_details.actual_check_in
 ├── زر الانصراف (Check Out)        <--- مفعل إذا كان data.working_card.can_check_out == true
 └── رسالة تنبيه الأهلية              <--- data.working_card.checkout_reason

[شاشة تفاصيل الحضور - Attendance Details]
 ├── الجدول الزمني (Schedule)        <--- data.attendance_details.schedule
 ├── حالة الحضور (Status)           <--- data.attendance_details.attendance_status
 └── تبويب السجل (History Tab)       <--- GET /attendance/history
      ├── عنوان اليوم (Label)         <--- record.day_date_label ("Monday, 13 May")
      ├── شارة الحالة (Badge)         <--- record.status_label ("Present" / "Off")
      ├── فترات الدوام (Time Range)   <--- record.time_range ("08:58 AM - 05:02 PM")
      └── إجمالي الساعات (Duration)    <--- record.duration_label ("8h 04m")

[شاشة المهام - Tasks Screen]
 ├── القائمة والبحث والفلاتر         <--- GET /tasks?status=...&priority=...
 ├── شريط التقدم (Progress Bar)     <--- task.progress (بين 0.0 و 1.0)
 ├── الفريق (Team Tag)              <--- task.team
 └── نقل الحالة بالزر السريع         <--- PATCH /tasks/{id}/status { "status": "completed" }
```
