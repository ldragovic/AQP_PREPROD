import basePath from "@salesforce/community/basePath";

export function withBasePath(path = "") {
    const normalizedBase = (basePath || "").replace(/\/+$/, "");
    const normalizedPath = String(path || "").replace(/^\/+/, "");

    if (!normalizedPath) {
        return normalizedBase || "/";
    }

    return `${normalizedBase}/${normalizedPath}`;
}

export function withVfPagePath(pageName = "") {
    const normalizedBase = (basePath || "").replace(/\/+$/, "");
    const baseWithoutLocale = normalizedBase.replace(/\/[a-z]{2}(?:[-_][a-z]{2})?$/i, "");
    const baseWithoutPortalCliente = baseWithoutLocale.replace(/\/portalecliente(?=\/|$)/gi, "");
    const normalizedPage = String(pageName || "").replace(/^\/+/, "");
    const vfBase = `${baseWithoutPortalCliente || ""}/portaleclientevforcesite`;

    if (!normalizedPage) {
        return `${vfBase}/apex`;
    }

    return `${vfBase}/apex/${normalizedPage}`;
}

export function isAbsoluteUrl(value = "") {
    return /^https?:\/\//i.test(String(value || ""));
}