import Toast from "lightning/toast";

const ALLOWED_VARIANTS = new Set(["error", "warning", "success", "info"]);
const ALLOWED_MODES = new Set(["dismissible", "pester", "sticky"]);
const NORMALIZED_PUNCTUATION = new Set([".", ",", ":", ";", "!"]);

function normalizeVariant(type, variantToast) {
    const requested = String(type || variantToast || "").toLowerCase();
    return ALLOWED_VARIANTS.has(requested) ? requested : "info";
}

function normalizeMode(mode) {
    const requested = String(mode || "").toLowerCase();
    return ALLOWED_MODES.has(requested) ? requested : "dismissible";
}

function isWhitespace(char) {
    return /\s/.test(char);
}

function isPunctuation(char) {
    return NORMALIZED_PUNCTUATION.has(char);
}

function getLastNonWhitespaceChar(text) {
    for (let index = text.length - 1; index >= 0; index -= 1) {
        if (!isWhitespace(text[index])) {
            return text[index];
        }
    }
    return null;
}

function getNextNonWhitespaceChar(chars, startIndex) {
    for (let index = startIndex; index < chars.length; index += 1) {
        if (!isWhitespace(chars[index])) {
            return chars[index];
        }
    }
    return null;
}

function normalizeToastText(text) {
    const source = String(text || "");
    const chars = Array.from(source);
    let normalized = "";

    for (let index = 0; index < chars.length; index += 1) {
        const char = chars[index];

        if (!isPunctuation(char)) {
            normalized += char;
            continue;
        }

        const previous = getLastNonWhitespaceChar(normalized);
        const next = getNextNonWhitespaceChar(chars, index + 1);
        const hasTextBefore = previous !== null && !isPunctuation(previous);
        const hasTextAfter = next !== null && !isPunctuation(next);

        if (!hasTextBefore || !hasTextAfter) {
            continue;
        }

        normalized = normalized.replace(/\s+$/, "");
        normalized += `${char} `;

        while (index + 1 < chars.length && isWhitespace(chars[index + 1])) {
            index += 1;
        }
    }

    return normalized.trim();
}

export function showLwrToast(context, title, messageToast, variantToast, type, mode) {
    const variant = normalizeVariant(type, variantToast);
    const toastMode = variant === "error" ? "sticky" : normalizeMode(mode);
    const resolvedTitle = title === undefined || title === "" ? variant : title;
    const fullMessage = normalizeToastText(`${resolvedTitle}: ${messageToast || ""}`);

    Toast.show(
        {
            label: fullMessage,
            // message: "\u00A0", non-breaking space per far leggere tutto nel titolo su mobile
            mode: toastMode,
            variant
        },
        context
    );
}