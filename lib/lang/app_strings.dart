/// AppStrings is a simple localization helper class.
/// It provides English and Arabic translations using a key-value system.

class AppStrings {
  /// Current selected language (default is English)
  static String language = "en";

  /// Change the current app language
  static void setLanguage(String lang) {
    language = lang;
  }

  /// Get translated text based on key and current language
  /// Get translated text based on key and current language
  static String get(String key) {
    return _values[language]?[key] ?? key;
  }

  /// All translations stored in a nested map:
  /// languageCode -> (key -> translated text)
  static const Map<String, Map<String, String>> _values = {
    // ================= ENGLISH =================
    "en": {
      // -------- GENERAL UI --------
      "fitness_tracker": "Fitness Tracker",
      "home": "Home",
      "save": "Save",
      "cancel": "Cancel",
      "add": "Add",
      "delete": "Delete",
      "edit": "Edit",
      "create": "Create",

      "language": "Language",
      "logout": "Logout",
      "profile": "Profile",
      "name": "name",
      "delete_account": "Delete Account",
      "are_you_sure?_this_will_delete_all_your_data.":
          "Are You Sure? This Will Delete All Your Data.",

      // -------- AUTHENTICATION --------
      "login": "Login",
      "register": "Register",
      "username": "Username",
      "email": "Email",
      "password": "Password",
      "dont_have_account": "Don't have an account?",
      "already_have_account": "Already have an account?",

      // -------- ERROR MESSAGES --------
      "enter_email": "Please enter your email",
      "enter_password": "Please enter your password",
      "enter_username": "Enter username",
      "invalid_login": "Invalid email or password",
      "email_exists": "Email already exists",
      "please_enter": "Please enter",
      "invalid_values": "Enter valid values",
      "no_meals": "No meals found",
      "no_library": "No meals in library",
      "added": "Added successfully",

      // -------- NAVIGATION --------
      "food": "Food",
      "workout": "Workout",
      "tdee": "TDEE",
      "body_fat": "Body Fat",

      // -------- HOME --------
      "set_goal": "Set Your Goal",
      "set_smart_goal": "Set as Smart Goal",
      "reset_goals": "Reset Goals",
      "estimated_calories": "Estimated Calories",
      "use_tdee": "Use TDEE Calculator",
      "set_goal_hint": "Set your daily goals to start tracking",
      "set_goal_title": "Set Your Goals",

      // -------- FOOD --------
      "breakfast": "Breakfast",
      "lunch": "Lunch",
      "dinner": "Dinner",
      "snacks": "Snacks",
      "create_meal": "Create Meal",
      "save_meal": "Save Meal",
      "edit_meal": "Edit Meal",
      "all_meals": "All Meals",
      "select_meal": "Select Meal",
      "meal_name": "Name",
      "description": "Description",
      "delete_meal": "Delete Meal",
      "delete_meal_confirm": "Delete Meal Confirm",
      "add_now": "Add Now",
      "no_meals_yet": "No Meals Yet",
      "create_your_first_meal_now?": "Create Your First Meal Now?",

      // -------- WORKOUT --------
      "add_workout": "Add Workout",
      "edit_workout": "Edit Workout",
      "exercise": "Exercise",
      "sets": "Sets",
      "reps": "Reps",
      "weight": "Weight",
      "note": "Note",
      "no_workouts": "No workouts yet",

      // -------- TDEE --------
      "tdee_calculator": "TDEE Calculator",
      "what_is_tdee": "What is TDEE?",
      "tdee_info_body":
          "TDEE is the number of calories your body burns daily based on activity level.",
      "calculate": "Calculate",
      "gender": "Gender",
      "male": "Male",
      "female": "Female",
      "age": "Age",
      "height": "Height",
      "formula": "Formula",
      "activity": "Activity",
      "goal": "Goal",
      "diet_type": "Diet Type",

      "cut": "Cut",
      "maintain": "Maintain",
      "bulk": "Bulk",

      "balanced": "Balanced",
      "high_protein": "High Protein",
      "low_carb": "Low Carb",

      "bmr": "BMR",
      "tdee_label": "TDEE (Maintenance)",
      "target_calories": "Target Calories",
      "calories": "calories",

      "protein": "Protein",
      "carbs": "Carbs",
      "fats": "Fats",
      "fiber": "Fiber",

      "smart_goal_saved": "Smart Goal Saved 🔥",
      "tdee_info_text":
          "TDEE calculator uses your basic data like gender, age, weight, and height to estimate your daily energy needs.\n\n"
          "There are different formulas used to calculate TDEE:\n\n"
          "1- Harris-Benedict Equation: one of the oldest formulas (1919) and less accurate compared to modern ones.\n\n"
          "2- Mifflin-St Jeor Equation: widely used today and considered more accurate based on modern studies.\n\n"
          "3- Katch-McArdle Equation: takes body fat percentage into account, making it the most accurate for people who know their body composition.",

      // -------- BODY FAT --------
      "body_fat_calc": "Body Fat Calculator",
      "body_fat_info": "Body Fat Info",
      "fat_mass": "Fat Mass",
      "lean_mass": "Lean Mass",
      "category": "Category",
      "neck": "neck",
      "waist": "waist",
      "body_fat_info_dialog":
          "Body fat percentage is a better indicator of fitness than body weight alone. "
          "It shows how much of your body is fat compared to muscle and other tissues.\n\n"
          "For accurate results, you should measure your body correctly using a tape measure.\n\n"
          "Men: measure neck and waist.\n"
          "Women: measure neck, waist, and hips.\n\n"
          "This helps you track fat loss while preserving muscle mass.",

      // -------- LOGIN UI --------
      "create_meal_title": "Create Meal",

      // -------- EXTRA --------
      "select_section": "Select Section",
      "breakfast_section": "Breakfast",
      "lunch_section": "Lunch",
      "dinner_section": "Dinner",
      "snacks_section": "Snacks",
      "search_meals": "Search meals...",
      "no_meals_found": "No meals found",
      "no_workouts_yet": "No workouts yet",
      "body_fat_calculator": "Body Fat Calculator",
      "body_fat_info_title": "Body Fat Info",
      "calculate_button": "Calculate",
      "reset": "Reset",
      "food_title": "Food",
      "workout_title": "Workout",
      "profile_title": "Profile",
      "language_title": "Language",
      "ok": "OK",
    },

    // ================= ARABIC =================
    "ar": {
      // -------- GENERAL UI --------
      "fitness_tracker": "متعقب اللياقة",
      "home": "الرئيسية",
      "save": "حفظ",
      "cancel": "إلغاء",
      "add": "إضافة",
      "delete": "حذف",
      "edit": "تعديل",
      "create": "اضافه",
      "language": "اللغة",
      "logout": "تسجيل خروج",
      "profile": "الملف الشخصي",
      "name": "اسم",
      "delete_account": "حذف الحساب",
      "are_you_sure?_this_will_delete_all_your_data.":
          "هل أنت متأكد؟ سيؤدي هذا إلى حذف جميع بياناتك.",

      // -------- AUTHENTICATION --------
      "login": "تسجيل الدخول",
      "register": "إنشاء حساب",
      "username": "اسم المستخدم",
      "email": "الإيميل",
      "password": "كلمة المرور",
      "dont_have_account": "ليس لديك حساب؟",
      "already_have_account": "لديك حساب بالفعل؟",

      // -------- ERROR MESSAGES --------
      "enter_email": "ادخل الإيميل",
      "enter_password": "ادخل كلمة المرور",
      "enter_username": "ادخل اسم المستخدم",
      "invalid_login": "بيانات غير صحيحة",
      "email_exists": "الإيميل موجود بالفعل",
      "please_enter": "من فضلك ادخل",
      "invalid_values": "ادخل قيم صحيحة",
      "no_meals": "لا يوجد وجبات",
      "no_library": "لا يوجد وجبات في المكتبة",
      "added": "تمت الإضافة",

      // -------- NAVIGATION --------
      "food": "الأكل",
      "workout": "تمارين",
      "tdee": "السعرات",
      "body_fat": "نسبة الدهون",

      // -------- HOME --------
      "set_goal": "حدد هدفك",
      "set_smart_goal": "تعيين كهدف ذكي",
      "reset_goals": "إعادة تعيين",
      "estimated_calories": "السعرات التقريبية",
      "use_tdee": "استخدام الحاسبة",
      "set_goal_hint": "حدد هدفك اليومي للبدء",
      "set_goal_title": "تحديد الأهداف",

      // -------- FOOD --------
      "breakfast": "فطار",
      "lunch": "غداء",
      "dinner": "عشاء",
      "snacks": "سناكس",
      "create_meal": "إضافة وجبة",
      "save_meal": "حفظ الوجبة",
      "edit_meal": "تعديل الوجبة",

      "all_meals": "كل الوجبات",
      "select_meal": "اختيار وجبة",
      "meal_name": "الاسم",
      "description": "الوصف",
      "delete_meal": "حذف الوجبة",
      "delete_meal_confirm": "تأكيد حذف الوجبة",
      "add_now": "أضف الآن",
      "no_meals_yet": "لا وجبات بعد",
      "create_your_first_meal_now?": "هل ترغب في تحضير وجبتك الأولى الآن؟",

      // -------- WORKOUT --------
      "add_workout": "إضافة تمرين",
      "edit_workout": "تعديل التمرين",
      "exercise": "التمرين",
      "sets": "مجموعات",
      "reps": "تكرارات",
      "weight": "الوزن",
      "note": "ملاحظة",
      "no_workouts": "لا يوجد تمارين",

      // -------- TDEE --------
      "tdee_calculator": "حاسبة السعرات",
      "what_is_tdee": "ما هو TDEE؟",
      "tdee_info_body": "هو عدد السعرات التي يحرقها جسمك يومياً حسب نشاطك.",
      "calculate": "احسب",

      "gender": "النوع",
      "male": "ذكر",
      "female": "أنثى",
      "age": "العمر",
      "height": "الطول",
      "formula": "المعادلة",
      "activity": "النشاط",
      "goal": "الهدف",
      "diet_type": "النظام",

      "cut": "تنشيف",
      "maintain": "ثبات",
      "bulk": "زيادة",

      "balanced": "متوازن",
      "high_protein": "بروتين عالي",
      "low_carb": "كارب قليل",

      "bmr": "معدل الحرق",
      "tdee_label": "السعرات اليومية",
      "target_calories": "السعرات المستهدفة",
      "calories": "السعرات",
      "protein": "بروتين",
      "carbs": "كارب",
      "fats": "دهون",
      "fiber": "ألياف",

      "smart_goal_saved": "تم حفظ الهدف 🔥",
      "tdee_info_text":
          "تعتمد حاسبة السعرات على إدخال بياناتك الأساسية مثل النوع والعمر والوزن والطول لتقدير احتياج الجسم اليومي من الطاقة.\n\n"
          "توجد عدة معادلات لحساب معدل الحرق:\n\n"
          "1- معادلة هاريس بنديكت: من أقدم المعادلات (1919) وتعتبر أقل دقة مقارنة بالمعادلات الحديثة.\n\n"
          "2- معادلة ميفلين سانت جيور: الأكثر استخدامًا حاليًا وتعتبر أدق حسب الدراسات الحديثة.\n\n"
          "3- معادلة كاتش ماكردل: تعتمد على نسبة الدهون في الجسم، وتعتبر الأدق لمن يعرف تركيب جسمه.",

      // -------- BODY FAT --------
      "body_fat_calc": "حاسبة الدهون",
      "body_fat_info": "معلومات الدهون",
      "fat_mass": "كتلة الدهون",
      "lean_mass": "الكتلة العضلية",
      "category": "التصنيف",
      "neck": "الرقبه",
      "waist": "الوسط",

      "body_fat_info_dialog":
          "نسبة الدهون في الجسم تعتبر مؤشر أدق من الوزن فقط لفهم لياقتك البدنية. "
          "هي توضح نسبة الدهون مقارنة بالعضلات وباقي مكونات الجسم.\n\n"
          "للحصول على نتائج دقيقة يجب قياس الجسم بطريقة صحيحة باستخدام شريط قياس.\n\n"
          "الرجال: يتم قياس الرقبة والوسط.\n"
          "النساء: يتم قياس الرقبة والوسط والورك.\n\n"
          "يساعدك هذا على متابعة خسارة الدهون مع الحفاظ على الكتلة العضلية.",

      // -------- EXTRA --------
      "create_meal_title": "إنشاء وجبة",
      "select_section": "اختار القسم",
      "search_meals": "ابحث عن وجبات...",
      "no_meals_found": "لا يوجد وجبات",
      "body_fat_calculator": "حاسبة الدهون",
      "body_fat_info_title": "معلومات الدهون",
      "calculate_button": "احسب",
      "reset": "إعادة تعيين",
      "food_title": "الأكل",
      "workout_title": "تمارين",
      "profile_title": "الملف الشخصي",
      "language_title": "اللغة",
      "ok": "حسناً",
    },
  };
}
