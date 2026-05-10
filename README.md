🌍 Country Explorer App
Addis Ababa University – Mobile Application Development (Unit 4)  
Student: Yasin Jama Ali
ID: ATE/4368/15
Instructor: Abel Tadesse
Track: A – Country Explorer App (REST Countries API)

📖 Description
Country Explorer is a Flutter application that lets users browse, search, and view detailed information about countries around the world.
It demonstrates networking, REST API integration, asynchronous programming, and local data persistence using SharedPreferences.

🚀 Features
Home Screen: Displays all countries with flags, names, and regions.

Search Screen: Allows searching countries by name using /name/{name} endpoint.

Detail Screen: Shows capital, population, region, area, and flag.

Favorites Screen: Saves favorite countries locally.

History Screen: Records previously viewed countries automatically.

Error Handling: Gracefully handles network errors, timeouts, and malformed data.

Pagination: Loads more countries as you scroll.

Retry Button: Appears when network errors occur.

🧩 API Endpoints Used
Purpose	Endpoint
Fetch all countries	GET /all?fields=name,capital,flags,region,population,area
Search by name	GET /name/{name}
Fetch by ISO code	GET /alpha/{code}


Base URL: https://restcountries.com/v3.1

🧠 Technical Highlights
HTTP Package: import 'package:http/http.dart' as http;

Timeout: 10 seconds on all requests.

Model Class: Country with fromJson, toJson, and final fields.

Service Layer: CountryApiService handles all HTTP logic and exceptions.

FutureBuilder: Manages loading, error, and data states.

Mounted Check: Ensures safe context use after async operations.

Local Storage: Favorites and history saved via SharedPreferences.

Clean Architecture:

Code
lib/
  models/
  services/
  screens/
  main.dart