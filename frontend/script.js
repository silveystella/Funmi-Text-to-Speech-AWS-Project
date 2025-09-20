//  Set API Gateway URL (replace if redeployed)
window.API_URL = "https://l08ba3m3mj.execute-api.us-east-1.amazonaws.com";

class TTSPipeline {
    constructor() {
        this.form = document.getElementById("ttsForm");
        this.textInput = document.getElementById("textInput");
        this.voiceSelect = document.getElementById("voiceSelect");
        this.audioPlayer = document.getElementById("audioPlayer");
        this.audioSection = document.getElementById("audioSection");
        this.successMessage = document.getElementById("successMessage");
        this.errorMessage = document.getElementById("errorMessage");
        this.errorText = document.getElementById("errorText");
        this.downloadBtn = document.getElementById("downloadBtn");
        this.downloadSection = document.getElementById("downloadSection");
        this.currentAudioUrl = null;

        if (this.form) {
            this.form.addEventListener("submit", this.handleSubmit.bind(this));
        }
        if (this.downloadBtn) {
            this.downloadBtn.addEventListener("click", this.downloadAudio.bind(this));
        }
    }

    async handleSubmit(e) {
        e.preventDefault();

        const text = this.textInput.value.trim();
        if (!text) {
            this.showError("Please enter some text.");
            return;
        }

        try {
            const response = await fetch(`${window.API_URL}/synthesize`, {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({
                    text: text,
                    voice_id: this.voiceSelect.value,
                    output_format: "mp3"
                })
            });

            if (!response.ok) {
                throw new Error(`Server error: ${response.status}`);
            }

            const data = await response.json();

            if (data.download_url) {
                this.showSuccess(data.download_url);
            } else {
                throw new Error("No audio URL returned from server.");
            }
        } catch (err) {
            console.error("TTS Error:", err);
            this.showError(err.message);
        }
    }

    showSuccess(url) {
        this.currentAudioUrl = url;

        //  Set audio player
        this.audioPlayer.src = url;
        this.audioPlayer.load();
        this.audioSection.classList.remove("hidden");

        //  Show success + enable download
        this.successMessage.classList.remove("hidden");
        this.downloadSection.classList.remove("hidden");
        this.downloadBtn.disabled = false;

        this.errorMessage.classList.add("hidden");
    }

    showError(msg) {
        this.errorText.textContent = msg;
        this.errorMessage.classList.remove("hidden");
        this.successMessage.classList.add("hidden");
        this.audioSection.classList.add("hidden");
        this.downloadSection.classList.add("hidden");
        this.currentAudioUrl = null;
    }

    downloadAudio() {
        if (!this.currentAudioUrl) {
            this.showError("No audio available to download.");
            return;
        }

        try {
            const link = document.createElement("a");
            link.href = this.currentAudioUrl;
            link.download = "speech.mp3";
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        } catch (err) {
            console.error("Download failed:", err);
            this.showError("Download failed. Try again.");
        }
    }
}

document.addEventListener("DOMContentLoaded", () => {
    new TTSPipeline();
});
