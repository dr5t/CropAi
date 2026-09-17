<div align="center">

  <img src="assets/images/app_logo.png" alt="CropAI Logo" width="120" style="border-radius: 24px; box-shadow: 0 8px 32px rgba(46, 204, 113, 0.25);" />

  # 🌾 CropAI
  ### *Intelligent Precision Agriculture & Crop Yield Forecasting Suite*

  [![Flutter Version](https://img.shields.io/badge/Flutter-%3E%3D3.5.0-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
  [![Dart Version](https://img.shields.io/badge/Dart-%3E%3D3.5.0%20%3C4.0.0-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
  [![OpenAI Vision](https://img.shields.io/badge/OpenAI-GPT--4o--mini-412991?style=for-the-badge&logo=openai&logoColor=white)](https://openai.com)
  [![Gemini AI](https://img.shields.io/badge/Google%20AI-Gemini%201.5%20Flash-4285F4?style=for-the-badge&logo=google&logoColor=white)](https://aistudio.google.com)
  [![Firebase](https://img.shields.io/badge/Firebase-Firestore%20Sync-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
  [![License](https://img.shields.io/badge/License-MIT-2ECC71?style=for-the-badge)](LICENSE)

  <p align="center">
    <strong>Empowering farmers, agronomists, and agribusinesses with real-time AI yield forecasting, satellite NDVI vegetation telemetry, computer vision crop pathology, and climate risk modeling.</strong>
  </p>

  <p align="center">
    <a href="#-key-features">Features</a> •
    <a href="#-system-architecture">Architecture</a> •
    <a href="#-ai--agronomic-engine">AI Engine</a> •
    <a href="#-getting-started">Getting Started</a> •
    <a href="#-api-keys--configuration">Configuration</a> •
    <a href="#-project-structure">Structure</a> •
    <a href="#-tech-stack">Tech Stack</a>
  </p>

</div>

---

## 📖 Table of Contents

- [Overview](#-overview)
- [Key Features](#-key-features)
- [System Architecture](#-system-architecture)
- [AI & Agronomic Engine](#-ai--agronomic-engine)
  - [Yield Prediction Formula](#yield-prediction-algorithm)
  - [Computer Vision Plant Pathology](#computer-vision-plant-pathology)
  - [Satellite & NDVI Indexing](#satellite--ndvi-vegetation-telemetry)
- [Screens & Workflows](#-screens--workflows)
- [Tech Stack](#-tech-stack)
- [Getting Started](#-getting-started)
  - [Prerequisites](#prerequisites)
  - [Installation](#installation)
- [API Keys & Configuration](#-api-keys--configuration)
- [Offline-First Resilience](#-offline-first-resilience)
- [Multi-Language Support (l10n)](#-multi-language-support-l10n)
- [Project Structure](#-project-structure)
- [Roadmap](#-roadmap)
- [Contributing](#-contributing)
- [License](#-license)

---

## 🌟 Overview

**CropAI** is a production-grade, offline-first mobile and desktop application developed in Flutter. It is designed to tackle the existential challenges facing modern agriculture: climate volatility, unpredictable yields, soil depletion, and late pest detection.

By synthesizing **soil chemistry (N-P-K & pH)**, **satellite climatology (NASA POWER & OpenWeather)**, **micro-economic MSP prices**, and **multimodal Computer Vision (OpenAI GPT-4o-mini & Google Gemini)**, CropAI provides hyper-localized, actionable farming recommendations before seeds even hit the furrow.

```
       🌱 Soil Chemistry + 🌦️ Hyper-Local Climatology + 🛰️ Satellite NDVI
                                     │
                                     ▼
                    ┌─────────────────────────────────┐
                    │       CropAI Inference Engine   │
                    │   Predictive Yield & Risk Model │
                    └─────────────────────────────────┘
                                     │
        ┌────────────────────────────┼────────────────────────────┐
        ▼                            ▼                            ▼
📈 Yield Forecast & MSP      🔬 Vision Disease Scan       💧 Irrigation & N-P-K
```

---

## ✨ Key Features

| Feature | Description | Engine / Provider |
| :--- | :--- | :--- |
| **🌾 AI Yield Forecasting** | Accurately forecasts crop yield (tons/acre) and gross/net income based on soil parameters, regional weather, and crop biological optimums. | Custom Heuristic Engine + ML |
| **🔬 Dual Vision Pathology** | Real-time plant disease detection and pest identification from leaf photography with organic verification filtering. | OpenAI GPT-4o-mini & Gemini 1.5 Flash |
| **🛰️ Satellite NDVI Telemetry** | Normalized Difference Vegetation Index (NDVI) mapping, topsoil moisture levels, surface temperature, and crop growth cycle stages. | NASA POWER API & Open-Meteo |
| **🌦️ Hyper-Local Weather** | Live weather tracking, UV index, humidity, wind velocity, and 7-day precipitation forecasts with automated farming alerts. | OpenWeatherMap 2.5/3.0 |
| **🧪 Soil Chemistry Profiling** | Field-level tracking of Nitrogen (N), Phosphorus (P), Potassium (K), pH level, soil moisture %, and 8 soil classification types. | Field Telemetry Input |
| **📊 Interactive Analytics** | Dynamic visual graphs, factor contribution breakdowns, historical yield trends, and risk radar matrices. | `fl_chart` Vector Engine |
| **📄 Automated PDF Reports** | Professional, export-ready agronomic reports for bank agricultural loans, crop insurance, and extension offices. | `pdf` & `open_filex` |
| **🏪 Agri-Vendor Directory** | Integrated marketplace linking farmers to certified seed, pesticide, and fertilizer suppliers with real-time MSP price indices. | APMC & Mandi Market Matrix |
| **🔔 Risk & Warning Radar** | Proactive alerts for drought warnings, flash flood risk, pest infestation conditions, and frost protection. | `flutter_local_notifications` |
| **📶 Offline-First Sync** | Continuous field functionality in zero-connectivity areas using local NoSQL caching with automatic background cloud sync. | Hive DB + Cloud Firestore + Workmanager |
| **🌐 Multilingual & Voice** | Native support for English, Hindi (हिंदी), and Marathi (मराठी) with integrated Speech-to-Text assistance. | `intl` + `speech_to_text` |

---

## 🏗️ System Architecture

CropAI is architected around clean, decoupled domain-driven features with a reactive unidirectional state flow and offline-first persistence.

```mermaid
graph TD
    subgraph UI_Layer ["📱 Presentation Layer (Flutter)"]
        UI_Home[Home & Farm Dashboard]
        UI_Pred[Prediction & Reports]
        UI_Vision[Camera & Crop Health Scan]
        UI_Sat[Satellite & Weather View]
    end

    subgraph State_Layer ["⚡ State & Routing Layer"]
        Router[GoRouter 14.x]
        Prov_Theme[ThemeProvider]
        Prov_Locale[LocaleProvider]
        Prov_Offline[OfflineModeProvider]
    end

    subgraph Domain_Services ["🧠 Intelligence & Service Layer"]
        AIService[AIPredictionService]
        VisionService[VisionAIService (OpenAI / Gemini)]
        WeatherService[WeatherService]
        SatService[SatelliteService]
    end

    subgraph Storage_Sync ["💾 Offline-First Data & Sync"]
        HiveBox[(Hive NoSQL Local DB)]
        Firestore[(Cloud Firestore Remote)]
        SyncWorker[BackgroundSyncService (Workmanager)]
    end

    subgraph External_APIs ["☁️ Cloud & Agronomic APIs"]
        OpenAI_API[OpenAI API (GPT-4o-mini Vision)]
        Gemini_API[Google Gemini 1.5 Flash]
        OWM_API[OpenWeatherMap API]
        NASA_API[NASA POWER Climatology API]
    end

    UI_Layer --> State_Layer
    State_Layer --> Domain_Services
    Domain_Services --> Storage_Sync
    Domain_Services --> External_APIs
    Storage_Sync <--> External_APIs
    HiveBox <==> SyncWorker <==> Firestore
```

---

## 🧠 AI & Agronomic Engine

### Yield Prediction Algorithm

The core predictive engine computes estimated yield ($Y_{\text{final}}$) as a function of the crop's baseline biological yield multiplied by compound environmental factor scores:

$$Y_{\text{final}} = Y_{\text{base}} \times f_{\text{pH}} \times f_{\text{soil}} \times f_{\text{nutrients}} \times f_{\text{moisture}} \times f_{\text{temp}} \times f_{\text{humidity}}$$

Where:
- **$f_{\text{pH}}$**: Scaled tolerance penalty derived from ideal crop pH:
  $$\max(0.5, 1.0 - |\text{pH}_{\text{actual}} - \text{pH}_{\text{ideal}}| \times 0.12)$$
- **$f_{\text{soil}}$**: Soil suitability coefficient derived from physical soil classification (e.g. *Loamy*, *Clay*, *Black Cotton*, *Red Laterite*).
- **$f_{\text{nutrients}}$**: Normalized mean of Nitrogen, Phosphorus, and Potassium adequacy against standardized agronomic requirements:
  $$\frac{f(N) + f(P) + f(K)}{3}, \quad \text{where } f(X) = \begin{cases} 1.0 & \text{if } X_{\text{actual}} \ge X_{\text{ideal}} \\ \max\left(0.5, \frac{X_{\text{actual}}}{X_{\text{ideal}}}\right) & \text{otherwise} \end{cases}$$
- **$f_{\text{temp}}$ & $f_{\text{moisture}}$**: Bell-curve environmental variance factors penalizing heat/water stress.

#### Five-Factor Risk Indices
- **Drought Risk**: Modeled on ambient relative humidity ($<40\%$), low soil moisture ($<30\%$), and deficient precipitation.
- **Flood Risk**: Modeled on torrential precipitation spikes ($>200\text{mm}$) and high humidity, adjusted for water-tolerant crops (e.g., Rice).
- **Disease & Fungal Risk**: High humidity combined with elevated warmth ($>30^\circ\text{C}$).
- **Pest Infestation Risk**: Warm, humid micro-climates conducive to insect breeding.

---

### Computer Vision Plant Pathology

CropAI features a unified vision diagnostic pipeline in `VisionAIService`:

1. **Input**: Photographic capture of affected foliage via camera or device gallery.
2. **Organic Material Gatekeeper**: Automatically validates whether the image contains genuine botanical subject matter. Non-plant images trigger the smart response:
   > *"It is not looking organic, please try with natural products."*
3. **Provider Auto-Detection**:
   - Keys starting with `sk-` route directly to **OpenAI's `gpt-4o-mini`** multimodal vision endpoint with base64 encoding.
   - Keys starting with `AIza` route to **Google Gemini 1.5 Flash**.
4. **Structured JSON Output**:
   ```json
   {
     "status": "Disease Detected",
     "disease": "Early Blight (Alternaria solani)",
     "confidence": "94%",
     "recommendation": "Apply Mancozeb or copper-based fungicide; ensure drip irrigation to prevent splash dispersal.",
     "color": "danger"
   }
   ```

---

### Satellite & NDVI Vegetation Telemetry

The satellite module interfaces with **NASA POWER API** and satellite meteorological observations:
- **NDVI Interpretation**:
  - `0.70 - 1.00`: Dense, highly active chlorophyll (Crop Health: **Excellent**)
  - `0.50 - 0.69`: Moderate canopy cover (Crop Health: **Good**)
  - `0.30 - 0.49`: Early vegetative or stressed foliage (Crop Health: **Moderate**)
  - `0.10 - 0.29`: Sparse seedling or degraded vegetation (Crop Health: **Poor**)
  - `< 0.10`: Bare soil, water, or rock (Crop Health: **Critical**)
- **Climatological Insights**: Surface evapotranspiration rates, solar irradiance ($\text{MJ/m}^2/\text{day}$), and topsoil moisture percentage.

---

## 📱 Screens & Workflows

```
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│  SplashScreen   │ ───>  │OnboardingScreen │ ───>  │  Register/Login │
└─────────────────┘       └─────────────────┘       └─────────────────┘
                                                             │
                                                             ▼
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│ FarmSetupScreen │ <───  │   HomeScreen    │ ───>  │ SoilInputScreen │
└─────────────────┘       └─────────────────┘       └─────────────────┘
                                   │
         ┌─────────────────────────┼─────────────────────────┐
         ▼                         ▼                         ▼
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│PredictionScreen │       │CropHealthScreen │       │ SatelliteScreen │
│ + Visualization │       │ (AI Vision Hub) │       │ + Weather Radar │
└─────────────────┘       └─────────────────┘       └─────────────────┘
         │                         │                         │
         ▼                         ▼                         ▼
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│  ReportsScreen  │       │  RecordsScreen  │       │ VendorDashboard │
│  (PDF Export)   │       │ (Past Seasons)  │       │ (Mandi Prices)  │
└─────────────────┘       └─────────────────┘       └─────────────────┘
```

- **`HomeScreen`**: Central dashboard displaying farm status cards, live micro-weather, quick diagnostic triggers, and agronomic insights.
- **`FarmSetupScreen` & `FarmListScreen`**: Geotag farm boundaries with GPS coordinates, acreage, and seasonal tags.
- **`SoilInputScreen`**: Calibrate N-P-K sliders, pH meters, moisture gauges, and soil category.
- **`CropSelectionScreen`**: Select from 15 supported staple & cash crops (Wheat, Rice, Maize, Cotton, Sugarcane, Soybean, Mustard, Potato, Tomato, Onion, etc.).
- **`PredictionDashboardScreen`**: View estimated yield in tons, total economic value in INR, recommended planting windows, and fertilizer ratios.
- **`VisualizationScreen`**: Multi-dimensional charts depicting factor impacts, risk distribution, and historic season comparisons.
- **`ReportsScreen`**: One-tap compile and preview of agronomic PDF summaries with direct sharing options.
- **`CropHealthScreen` & `CameraScreen`**: Capture plant leaves for immediate AI pathology diagnosis.
- **`SatelliteScreen`**: Map-based NDVI canopy inspection and NASA POWER climatology charts.
- **`WeatherScreen`**: 7-day precipitation, wind, UV, and humidity forecasts.
- **`VendorDashboardScreen`**: Certified agri-vendor directory and live mandi price charts.
- **`ProfileScreen`**: Manage language (English, Hindi, Marathi), toggle Dark/Light Cyber-Agri theme, and configure custom API keys.

---

## 💻 Tech Stack

### Core Framework & State
- **Flutter SDK**: `>=3.5.0 <4.0.0`
- **Dart SDK**: Modern null-safe Dart
- **Provider**: Unidirectional state management (`ThemeProvider`, `LocaleProvider`, `OfflineModeProvider`)
- **GoRouter (`^14.2.5`)**: Declarative deep-linking and state-preserving navigation

### Artificial Intelligence & Computer Vision
- **OpenAI API**: GPT-4o-mini multimodal vision for leaf pathology
- **Google Generative AI (`^0.4.7`)**: Gemini 1.5 Flash vision integration
- **Speech-to-Text (`^7.3.0`)**: Voice input assistance for rural accessibility

### Geospatial & Climatology
- **Flutter Map (`^8.2.2`) & LatLong2**: Interactive vector and raster mapping with OpenStreetMap tiles
- **Geolocator (`^14.0.2`)**: Real-time GPS field coordinate acquisition
- **NASA POWER API**: Agroclimatology and solar irradiance telemetry
- **OpenWeatherMap API**: Hyper-local weather and 7-day forecasting

### Offline Storage & Cloud Backend
- **Hive (`^2.2.3`) & Hive Flutter (`^1.1.0`)**: Ultra-fast local key-value and NoSQL document storage
- **Cloud Firestore (`^5.0.0`) & Firebase Core (`^3.0.0`)**: Real-time cloud sync
- **Workmanager (`^0.9.0+3`)**: Headless background task scheduling and sync execution
- **Connectivity Plus (`^7.0.0`)**: Network state change listener

### UI / UX & Design System
- **FL Chart (`^0.68.0`)**: Interactive agronomic charts and risk radars
- **Glassmorphism (`blur: ^4.0.0`)**: Backdrop filters and glowing translucent cards
- **Animations**: `animate_do`, `flutter_staggered_animations`, `lottie`, `shimmer`
- **Typography & Icons**: `font_awesome_flutter`, `cupertino_icons`
- **PDF Generation**: `pdf (^3.11.3)` and `open_filex (^4.7.0)`

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed (version `>=3.5.0`)
- [Dart SDK](https://dart.dev/get-dart) installed
- Android Studio / Xcode / VS Code configured with Flutter plugins
- Git installed

### Installation

1. **Clone the Repository**:
   ```bash
   git clone https://github.com/dr5t/CropAi.git
   cd CropAi
   ```

2. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

3. **Verify Configuration**:
   ```bash
   flutter doctor
   ```

4. **Run the Application**:
   ```bash
   # Run on connected mobile device or emulator
   flutter run

   # Run on Chrome for Web testing
   flutter run -d chrome

   # Run on macOS desktop
   flutter run -d macos
   ```

---

## 🔑 API Keys & Configuration

CropAI comes configured with sensible defaults, while offering seamless custom API key integration directly through the app UI or configuration files.

### 1. Application Constants Configuration
Centralized configuration is located in [`lib/core/constants/app_constants.dart`](lib/core/constants/app_constants.dart):

```dart
class AppConstants {
  // Weather API (OpenWeatherMap)
  static const String weatherApiKey = 'YOUR_OPENWEATHERMAP_API_KEY';

  // OpenAI API Key for GPT-4o-mini Plant Pathology
  static const String openAiApiKey = 'sk-YOUR_OPENAI_API_KEY';

  // Optional: Google Maps & Twilio SMS Alerts
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';
  static const String twilioAccountSid = 'YOUR_TWILIO_ACCOUNT_SID';
  static const String twilioAuthToken = 'YOUR_TWILIO_AUTH_TOKEN';
  static const String twilioPhoneNumber = '+1234567890';
}
```

### 2. In-App Key Customization
When scanning plants via **Crop Health** or **Camera Screen**, users can enter or update keys on the fly:
- **OpenAI Key** (`sk-...`): Uses OpenAI's `gpt-4o-mini` Vision API.
- **Gemini Key** (`AIzaSy...`): Uses Google's `gemini-1.5-flash` API.

Keys are securely persisted in encrypted device preferences via `SharedPreferences`.

---

## 📶 Offline-First Resilience

Agriculture happens in the field, often kilometers away from cellular towers. CropAI was engineered from day one to operate offline:

1. **Local Reads & Writes**: All farm entries, soil inputs, and past yield records are written immediately to local Hive NoSQL boxes (`farmer_box`, `farms_box`, `predictions_box`, `weather_box`).
2. **Weather Fallback**: When offline, the weather service serves cached weather with a `'source': 'cached'` indicator and timestamp.
3. **Background Sync Worker**: As soon as internet connectivity is detected by `connectivity_plus`, `BackgroundSyncService` executes batch writes to Cloud Firestore.

---

## 🌐 Multi-Language Support (l10n)

CropAI is designed for accessibility across rural communities and supports 3 major languages out of the box:

- 🇬🇧 **English** (`en`)
- 🇮🇳 **Hindi** (`hi` - हिंदी)
- 🇮🇳 **Marathi** (`mr` - मराठी)

Switching languages dynamically updates all UI components and date formatting without requiring an app restart.

---

## 📂 Project Structure

```
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart          # Central constants, MSP prices, API URLs
│   ├── l10n/
│   │   └── locale_provider.dart        # English, Hindi, Marathi localization
│   ├── models/
│   │   └── models.dart                 # Farmer, Farm, Prediction, Weather, Alert models
│   ├── network/
│   │   ├── background_sync_service.dart# Headless background sync via Workmanager
│   │   └── offline_mode_provider.dart  # Reactive network state listener
│   ├── router/
│   │   └── app_router.dart             # GoRouter route declarations & parameters
│   ├── storage/
│   │   ├── database_service.dart       # Hive NoSQL caching implementation
│   │   └── firebase_service.dart       # Cloud Firestore batch sync
│   ├── theme/
│   │   ├── app_theme.dart              # Cyber-Agri Dark & Light color palettes
│   │   └── theme_provider.dart         # Theme state manager
│   └── widgets/
│       ├── animated_button.dart        # Micro-animated tactile action buttons
│       ├── app_background.dart         # Mesh gradient & glass backdrop wrapper
│       ├── glass_card.dart             # Frosted glass container with glow borders
│       └── tractor_loader.dart         # Custom thematic loading animation
├── features/
│   ├── admin/screens/                  # Administrative telemetry & usage metrics
│   ├── alerts/screens/                 # Real-time agronomic risk alerts
│   ├── auth/screens/                   # Splash, Onboarding, Login, Registration
│   ├── crop/screens/                   # Crop selection & leaf health analysis
│   ├── farm/screens/                   # Farm management & geographic profiling
│   ├── home/                           # Main dashboard & quick actions
│   ├── prediction/
│   │   ├── screens/                    # Prediction dashboard, charts, reports, camera
│   │   └── services/
│   │       ├── ai_prediction_service.dart # Agronomic yield & risk heuristics
│   │       └── vision_ai_service.dart     # Dual OpenAI & Gemini vision engine
│   ├── profile/screens/                # Farmer settings, language, theme toggle
│   ├── records/screens/                # Historical crop records & offline archives
│   ├── satellite/
│   │   ├── screens/                    # NDVI map screen & canopy health
│   │   └── services/satellite_service.dart # NASA POWER & open-meteo client
│   ├── soil/screens/                   # N-P-K & pH input calibrations
│   ├── vendor/screens/                 # Agri-input marketplace & Mandi rates
│   └── weather/
│       ├── screens/                    # 7-day forecast & weather metrics
│       └── services/weather_service.dart  # OpenWeatherMap client & cache
├── firebase_options.dart               # Generated Firebase initialization options
└── main.dart                           # Flutter app entry point & providers
```

---

## 🗺️ Roadmap

- [x] Dual Vision AI engine (OpenAI GPT-4o-mini & Google Gemini 1.5 Flash).
- [x] NASA POWER & OpenWeatherMap agroclimatology integrations.
- [x] Full offline-first caching with Hive and automatic Firestore sync.
- [x] Multilingual l10n support (English, Hindi, Marathi).
- [ ] IoT soil sensor Bluetooth/LoRa telemetry sync (ESP32 / Arduino).
- [ ] Direct WhatsApp / SMS advisory alerts via Twilio webhook.
- [ ] Drone multispectral imagery upload support for sub-field NDVI mapping.
- [ ] AI Audio Agronomist (Full voice interactive dialogue in vernacular languages).

---

## 🤝 Contributing

Contributions are what make the open-source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

Distributed under the MIT License. See `LICENSE` for more information.

---

<div align="center">
  <sub>Built with ❤️ for farmers and agronomists worldwide. <strong>Predict. Plan. Prosper.</strong></sub>
</div>
