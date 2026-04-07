// Asansör Simülasyonu Web UI - JavaScript
class ElevatorSimulation {
  constructor() {
    this.isRunning = false;
    this.simulationTime = 0;
    this.totalPassengers = 0;
    this.processedRequests = 0;
    this.floorRequests = [0, 0, 0, 0, 0];
    this.floorArrivals = [0, 0, 0, 0, 0];
    this.elevatorPositions = [0, 0, 0, 0, 0];
    this.activityLog = [];

    this.initializeEventListeners();
    this.startSimulation();
  }

  initializeEventListeners() {
    document
      .getElementById("start-simulation")
      .addEventListener("click", () => this.startSimulation());
    document
      .getElementById("stop-simulation")
      .addEventListener("click", () => this.stopSimulation());
    document
      .getElementById("reset-simulation")
      .addEventListener("click", () => this.resetSimulation());
  }

  startSimulation() {
    if (this.isRunning) return;

    this.isRunning = true;
    this.addToLog("Simülasyon başlatıldı", "success");
    this.simulationLoop();
  }

  stopSimulation() {
    this.isRunning = false;
    this.addToLog("Simülasyon durduruldu", "warning");
  }

  resetSimulation() {
    this.isRunning = false;
    this.simulationTime = 0;
    this.totalPassengers = 0;
    this.processedRequests = 0;
    this.floorRequests = [0, 0, 0, 0, 0];
    this.floorArrivals = [0, 0, 0, 0, 0];
    this.elevatorPositions = [0, 0, 0, 0, 0];
    this.activityLog = [];

    this.updateUI();
    this.addToLog("Simülasyon sıfırlandı", "info");
  }

  simulationLoop() {
    if (!this.isRunning) return;

    // Simüle edilmiş veri üretimi
    this.generateSimulationData();
    this.updateUI();

    // 1 saniye sonra tekrar çalıştır
    setTimeout(() => this.simulationLoop(), 1000);
  }

  generateSimulationData() {
    this.simulationTime++;

    // Rastgele yolcu gelişi simülasyonu
    if (Math.random() < 0.3) {
      const floor = Math.floor(Math.random() * 5);
      const passengers = Math.floor(Math.random() * 9) + 1;
      this.floorRequests[floor] += passengers;
      this.totalPassengers += passengers;
      this.addToLog(`${passengers} yolcu ${floor}. kata geldi`, "info");
    }

    // Rastgele asansör hareketi simülasyonu
    if (Math.random() < 0.2) {
      const elevatorId = Math.floor(Math.random() * 5);
      const newFloor = Math.floor(Math.random() * 5);
      this.moveElevator(elevatorId, newFloor);
    }

    // Rastgele yolcu indirme simülasyonu
    if (Math.random() < 0.15) {
      const floor = Math.floor(Math.random() * 5);
      const passengers = Math.floor(Math.random() * 5) + 1;
      this.floorArrivals[floor] += passengers;
      this.processedRequests++;
      this.addToLog(`${passengers} yolcu ${floor}. katta indirildi`, "success");
    }
  }

  moveElevator(elevatorId, targetFloor) {
    this.elevatorPositions[elevatorId] = targetFloor;
    this.addToLog(
      `Asansör ${elevatorId + 1} ${targetFloor}. kata gidiyor`,
      "info",
    );
  }

  updateUI() {
    // Simülasyon zamanını güncelle
    const minutes = Math.floor(this.simulationTime / 60);
    const seconds = this.simulationTime % 60;
    document.getElementById("simulation-time").textContent =
      `${minutes.toString().padStart(2, "0")}:${seconds.toString().padStart(2, "0")}`;

    // İstatistikleri güncelle
    document.getElementById("total-passengers").textContent =
      this.totalPassengers;
    document.getElementById("processed-requests").textContent =
      this.processedRequests;

    // Kat isteklerini güncelle
    for (let i = 0; i < 5; i++) {
      document.getElementById(`floor-${i}-requests`).textContent =
        this.floorRequests[i];
      document.getElementById(`floor-${i}-arrivals`).textContent =
        this.floorArrivals[i];
    }

    // Asansör pozisyonlarını güncelle
    for (let i = 0; i < 5; i++) {
      const elevator = document.getElementById(`elevator-${i}`);
      const floorHeight = 80; // Her katın yüksekliği
      const topPosition = (4 - this.elevatorPositions[i]) * floorHeight;
      elevator.style.top = `${topPosition}px`;
    }
  }

  addToLog(message, type = "info") {
    const timestamp = new Date().toLocaleTimeString();
    const logEntry = document.createElement("div");
    logEntry.className = `text-sm ${this.getLogColor(type)}`;
    logEntry.innerHTML = `<span class="text-gray-400">[${timestamp}]</span> ${message}`;

    const logContainer = document.getElementById("activity-log");
    logContainer.appendChild(logEntry);
    logContainer.scrollTop = logContainer.scrollHeight;

    // Maksimum 50 log girişi tut
    while (logContainer.children.length > 50) {
      logContainer.removeChild(logContainer.firstChild);
    }
  }

  getLogColor(type) {
    const colors = {
      info: "text-blue-600",
      success: "text-green-600",
      warning: "text-yellow-600",
      error: "text-red-600",
    };
    return colors[type] || colors["info"];
  }
}

// Sayfa yüklendiğinde simülasyonu başlat
document.addEventListener("DOMContentLoaded", () => {
  new ElevatorSimulation();
});

// Gerçek zamanlı veri güncellemesi için WebSocket bağlantısı (opsiyonel)
class WebSocketConnection {
  constructor() {
    this.ws = null;
    this.connect();
  }

  connect() {
    try {
      // WebSocket sunucusu varsa bağlan
      this.ws = new WebSocket("ws://localhost:8080/elevator-simulation");

      this.ws.onopen = () => {
        console.log("WebSocket bağlantısı kuruldu");
      };

      this.ws.onmessage = (event) => {
        const data = JSON.parse(event.data);
        this.handleSimulationData(data);
      };

      this.ws.onclose = () => {
        console.log("WebSocket bağlantısı kapatıldı");
        // 5 saniye sonra yeniden bağlanmaya çalış
        setTimeout(() => this.connect(), 5000);
      };
    } catch (error) {
      console.log(
        "WebSocket bağlantısı kurulamadı, simülasyon modunda çalışıyor",
      );
    }
  }

  handleSimulationData(data) {
    // Java simülasyonundan gelen verileri işle
    if (data.type === "elevator_move") {
      // Asansör hareket verisi
    } else if (data.type === "passenger_request") {
      // Yolcu istek verisi
    }
  }
}

// WebSocket bağlantısını başlat (opsiyonel)
// new WebSocketConnection();
