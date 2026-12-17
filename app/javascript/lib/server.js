// Saves a change in the background and shows how it went at the top of the page.

let lastSave = Promise.resolve();

const showStatus = (message, isProblem) => {
  const status = document.getElementById("save-status");
  if (status) {
    status.innerText = message;
    status.classList.toggle("text-warning", isProblem);
  }
};

const sendRequest = async (url, method, formData) => {
  showStatus("Saving...", false);

  try {
    const response = await fetch(url, {
      method: method,
      headers: {
        "Accept": "application/json",
        "X-CSRF-Token": document.querySelector("meta[name=csrf-token]")?.content
      },
      body: formData
    });
    const data = await response.json();

    if (response.ok) {
      showStatus("All changes saved", false);
      return data;
    }
    showStatus(`Not saved: ${data.errors.join(", ")}`, true);
  } catch (error) {
    showStatus("That change wasn't saved. Check your connection and try again.", true);
  }
  return null;
};

// Returns the data from the server, or null if the change wasn't saved.
// Each save waits for the one before it, so the changes always arrive in the right order.
export const sendToServer = (url, method, formData) => {
  lastSave = lastSave.then(() => sendRequest(url, method, formData));
  return lastSave;
};

// Turbo also waits for the last save before it loads a page or submits a form.
// Without this, the next page could still show the old numbers.
document.addEventListener("turbo:before-fetch-request", async (event) => {
  event.preventDefault();
  await lastSave;
  event.detail.resume();
});
