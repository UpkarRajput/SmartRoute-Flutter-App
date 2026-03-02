# 🗺️ SmartRoute Optimizer

![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)

**Live Demo:** [smartroute-upkar.netlify.app](https://smartroute-upkar.netlify.app)

Most navigation apps just give you the fastest route or the shortest physical distance. But what if you aren't in a rush and just want to save gas? 

I built **SmartRoute Optimizer** to solve that. It’s a custom routing engine built from scratch in Flutter that actually understands car physics. It lets you optimize your road trip based on three distinct goals: **Shortest Distance**, **Fastest Time**, or **Lowest Fuel (Eco-Routing)**.

<img width="2870" height="1516" alt="image" src="https://github.com/user-attachments/assets/ad26aea4-81e3-4ad3-902c-dde9dba20030" />

---

## 🚀 The Engineering Challenge (How it works)

The core of this app isn't the map UI—it's a dynamically weighted **Dijkstra's Algorithm** running under the hood. 

The biggest headache in building this was the "Single Corridor" problem. If you run a standard graph algorithm, the shortest physical path is almost always the fastest and cheapest, so the algorithm just spits out the same route three times. 

To fix this, I had to force the algorithm to understand real-world physics:
* **Highways:** You can drive fast (100 km/h), but high aerodynamic drag ruins your fuel economy (9 km/L).
* **City Roads:** You drive much slower (30 km/h), but steady, low RPMs give you great fuel economy (22 km/L).

By injecting these trade-offs into the graph edges, the algorithm is forced to make smart choices. If you click "Eco-Mode," the math will intentionally take you on a 200km detour just to avoid a gas-guzzling highway.

---

## ✨ Features

* **Multi-Objective Routing:** Swaps the edge weights (distance, time, fuel) mid-calculation to completely change the path logic.
* **Live Autocomplete Search:** Connected to the OpenStreetMap Nominatim API. I built a custom 500ms debounce timer so the search feels instant without spamming the API and getting rate-limited.
* **Dynamic UI:** The map automatically calculates bounds and zooms to perfectly frame your generated route.

### The Routes in Action
*(Drag and drop your three route screenshots below to show how the algorithm picks different paths!)*

| ⏱️ Fastest (Time) | 📏 Shortest (Distance) | 🍃 Eco (Fuel) |
| :---: | :---: | :---: |
| <img width="2828" height="1480" alt="image" src="https://github.com/user-attachments/assets/e527d184-d68a-45ee-8f87-584b66fd32b2" /> | <img width="2854" height="1498" alt="image" src="https://github.com/user-attachments/assets/a428b53a-57cf-4670-9d9a-8e3ef545566d" /> | <img width="2846" height="1480" alt="image" src="https://github.com/user-attachments/assets/392c7dcd-eac6-49f5-aa59-ea9880ea3aa6" /> |
| *Stays on highways* | *Pure Haversine distance* | *Takes slower, efficient roads* |

---

## 💻 Run it Locally

If you want to pull down the code and test the algorithm yourself:

1. Clone this repo: `git clone https://github.com/UpkarRajput/SmartRoute-Flutter-App.git`
2. Make sure you have the [Flutter SDK](https://docs.flutter.dev/get-started/install) installed.
3. Fetch the packages: `flutter pub get`
4. Run the app: `flutter run`

---

## 🔮 What's Next?
Right now, the graph network is a static mesh of predefined Indian cities and road types. The next steps for this project would be:
1. Hooking it up to a live Traffic API to dynamically change road weights based on current congestion.
2. Factoring in topographic elevation data (because driving uphill ruins fuel economy!).

---
*Built by Upkar Singh (UID: 22BCS10063). If you're looking at this for recruiting purposes, feel free to test the live link at the top or reach out to me about the data structures used here!*
