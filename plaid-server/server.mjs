import { createServer } from "node:http";

const port = Number(process.env.PORT ?? 8080);
const environment = process.env.PLAID_ENV ?? "sandbox";
const baseURL = environment === "sandbox"
    ? "https://sandbox.plaid.com"
    : "https://production.plaid.com";
const linkedItems = new Map();

function requireConfiguration() {
    if (!process.env.PLAID_CLIENT_ID || !process.env.PLAID_SECRET) {
        throw new Error("PLAID_CLIENT_ID and PLAID_SECRET must be set in plaid-server/.env.");
    }
}

async function plaid(path, body) {
    requireConfiguration();
    const response = await fetch(`${baseURL}${path}`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
            client_id: process.env.PLAID_CLIENT_ID,
            secret: process.env.PLAID_SECRET,
            ...body
        })
    });
    const payload = await response.json();
    if (!response.ok) {
        throw new Error(payload.error_message ?? "Plaid request failed.");
    }
    return payload;
}

function json(response, status, body) {
    response.writeHead(status, {
        "Content-Type": "application/json",
        "Access-Control-Allow-Origin": "*"
    });
    response.end(JSON.stringify(body));
}

function readBody(request) {
    return new Promise((resolve, reject) => {
        let raw = "";
        request.on("data", chunk => { raw += chunk; });
        request.on("end", () => {
            try { resolve(raw ? JSON.parse(raw) : {}); } catch { reject(new Error("Invalid JSON body.")); }
        });
        request.on("error", reject);
    });
}

createServer(async (request, response) => {
    if (request.method === "OPTIONS") {
        response.writeHead(204, { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "Content-Type" });
        response.end();
        return;
    }

    try {
        const body = await readBody(request);
        if (request.method === "POST" && request.url === "/v1/plaid/link-token") {
            const result = await plaid("/link/token/create", {
                client_name: "Paevos",
                language: "en",
                country_codes: ["US"],
                products: ["transactions"],
                user: { client_user_id: body.userId ?? "paevos-sandbox-user" }
            });
            return json(response, 200, { linkToken: result.link_token, expiration: result.expiration });
        }

        if (request.method === "POST" && request.url === "/v1/plaid/exchange") {
            const result = await plaid("/item/public_token/exchange", { public_token: body.publicToken });
            linkedItems.set(body.userId ?? "paevos-sandbox-user", {
                accessToken: result.access_token,
                institutionName: body.institutionName ?? "Connected bank"
            });
            return json(response, 200, { itemId: result.item_id });
        }

        if (request.method === "POST" && request.url === "/v1/plaid/accounts") {
            const item = linkedItems.get(body.userId ?? "paevos-sandbox-user");
            if (!item) {
                return json(response, 404, { error: "No linked Sandbox account is available yet." });
            }
            const result = await plaid("/accounts/get", { access_token: item.accessToken });
            const accounts = result.accounts.map(account => ({
                id: account.account_id,
                institutionName: item.institutionName,
                name: account.name,
                mask: account.mask ?? "",
                type: account.type,
                subtype: account.subtype ?? "",
                current: account.balances.current ?? 0,
                available: account.balances.available ?? account.balances.current ?? 0,
                creditLimit: account.balances.limit ?? null
            }));
            return json(response, 200, { accounts });
        }

        return json(response, 404, { error: "Not found" });
    } catch (error) {
        return json(response, 400, { error: error instanceof Error ? error.message : "Unexpected server error." });
    }
}).listen(port, () => {
    console.log(`Paevos Plaid ${environment} server is listening on http://127.0.0.1:${port}`);
});
