
/**
 * JosJis Liquidity Locker
 * Main application script.
 *
 * Responsibilities:
 * - Display the current year in the footer.
 * - Initialize basic protocol information.
 * - Prepare the application for future Web3 integration.
 */

"use strict";

/**
 * Application configuration.
 */
const APP_CONFIG = {
    network: "Polygon",
    protocol: "Uniswap V4",
    lockDurationDays: 7,
    status: "In Development"
};

/**
 * Update the footer year.
 */
function updateFooterYear() {
    const footerYear = document.getElementById("footer-year");

    if (!footerYear) {
        return;
    }

    footerYear.textContent = new Date().getFullYear();
}

/**
 * Initialize protocol information.
 */
function initializeProtocol() {
    const networkElement = document.getElementById("network-name");
    const protocolElement = document.getElementById("protocol-name");
    const durationElement = document.getElementById("lock-duration");
    const statusElement = document.getElementById("protocol-status");

    if (networkElement) {
        networkElement.textContent = APP_CONFIG.network;
    }

    if (protocolElement) {
        protocolElement.textContent = APP_CONFIG.protocol;
    }

    if (durationElement) {
        durationElement.textContent =
            `${APP_CONFIG.lockDurationDays} Days`;
    }

    if (statusElement) {
        statusElement.textContent = APP_CONFIG.status;
    }
}

/**
 * Initialize the application.
 */
function initializeApp() {
    updateFooterYear();
    initializeProtocol();

    console.info("JosJis Liquidity Locker initialized.");
}

/**
 * Start the application after the document is ready.
 */
document.addEventListener("DOMContentLoaded", initializeApp);
