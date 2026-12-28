# Connect a Microsoft Fabric Data Agent to ChatGPT via MCP

[Back to project overview](../README.md)

This guide documents the configuration used to connect the published **SaaS Analytics - Semantic Views** Fabric Data Agent to ChatGPT as a custom MCP plugin named **SaaS Analytics - Fabric**.

The connection uses the native MCP endpoint of the published Fabric Data Agent and Microsoft Entra ID OAuth authentication. No custom MCP server, proxy, Azure Function, or additional application code is required for this setup.

## Architecture

```text
ChatGPT
    |
    | MCP over HTTPS (Streamable HTTP)
    | Microsoft Entra ID delegated OAuth access token
    v
Published Fabric Data Agent (MCP server)
    |
    +-- Bookings semantic view
    +-- ARR semantic view
    +-- Product Usage semantic view
    +-- Account Knowledge (Lakehouse)
```

The published agent exposes a single MCP tool that accepts a natural-language question. Fabric performs the data retrieval and business analytics using the agent's configured sources and instructions. ChatGPT acts as the external orchestrator and can present or visualize the returned results.

## Prerequisites

- A Fabric workspace assigned to an active paid F2 or higher Fabric capacity (or a supported Power BI Premium per-capacity SKU).
- A configured, published Fabric Data Agent with access to its data sources.
- Required Fabric tenant settings for AI processing and data storage enabled.
- A Microsoft Entra organizational account in the Fabric tenant, with permission to register an application or access to an administrator who can do so.
- ChatGPT web access with permission to add a custom MCP server. Availability depends on the account, workspace settings, and security policies. The workflow described here was successfully used with a personal ChatGPT Plus account.
- Network access to the Fabric MCP endpoint from ChatGPT.

## 1. Get the Fabric Data Agent MCP endpoint

1. Open the Fabric workspace and the Data Agent.
2. Publish the Data Agent if it has not already been published. If the configuration has changed, publish the latest version.
3. Open the agent's **Settings** (the gear icon).
4. Select **Model Context Protocol**.
5. Copy the **MCP server URL**.

The Model Context Protocol settings also expose the server name, tool name, and tool description.

The endpoint follows this pattern:

```text
https://api.fabric.microsoft.com/v1/mcp/workspaces/<workspace-id>/dataagents/<data-agent-id>/agent
```

Use the actual URL shown in the Fabric UI rather than constructing it manually.

<!-- Add the Fabric settings screenshot at images/00-fabric-data-agent-mcp-settings.png, then uncomment the following line:
![Fabric Data Agent Model Context Protocol settings](images/00-fabric-data-agent-mcp-settings.png)
-->

A useful tool description helps ChatGPT determine when to invoke the agent. For this project, the description is:

> SaaS Business Analytics Agent providing access to financial metrics, ARR scenarios, bookings, customer account information, student engagement, and product adoption. Answers business questions using governed semantic views and predefined business rules.

Publish the agent again after changing its description so the published MCP tool advertises the updated description.

## 2. Start creating the custom MCP plugin in ChatGPT

1. Open [ChatGPT Plugins](https://chatgpt.com/plugins).
2. Select the plus button and choose **Add custom MCP server**.
3. Configure the initial fields:

| Field | Value |
| --- | --- |
| Name | SaaS Analytics - Fabric |
| Description | Business analytics agent for ARR, bookings, customer accounts, student engagement, and product usage. |
| Connection | Server URL |
| Server URL | The MCP server URL copied from Fabric |
| Authentication | OAuth |

![Add custom MCP server dialog in ChatGPT](images/01-chatgpt-add-custom-mcp-server.png)

After entering the Fabric MCP server URL, open **Advanced OAuth settings**. ChatGPT discovers the Microsoft OAuth endpoints and the Fabric token scope from the server.

Fabric Data Agent MCP does not support Dynamic Client Registration (DCR) or Client ID Metadata Documents (CIMD). For that reason, use a **User-Defined OAuth Client** and register the client in Microsoft Entra ID.

Copy the complete **Callback URL** from the ChatGPT advanced OAuth settings. Keep this dialog open while configuring the Entra application.

## 3. Register the OAuth application in Microsoft Entra ID

1. Open the [Microsoft Entra admin center](https://entra.microsoft.com/) in another browser tab.
2. Sign in with the organizational account associated with the Fabric tenant. Verify that the correct directory is selected.
3. Navigate to **Entra ID > App registrations > New registration**.

![Initial Microsoft Entra application registration form](images/02-entra-register-application.png)

Configure the application as follows. The screenshot shows the initial form, before selecting the values below.

| Field | Value |
| --- | --- |
| Name | ChatGPT Fabric Data Agent |
| Supported account types | Multiple Entra ID tenants |
| Tenant access | Allow all tenants |
| Redirect URI platform | Web |
| Redirect URI | Exact Callback URL copied from ChatGPT |

The older UI may label the multitenant account type **Accounts in any organizational directory (Multitenant)**. This guide uses the multitenant option to match the automatically discovered `organizations` OAuth endpoints. For production, review tenant restrictions and identity policies before choosing the account type.

4. Select **Register**.
5. From the application's **Overview** page, copy the **Application (client) ID**. This is the OAuth client ID used in ChatGPT.

![Microsoft Entra application overview with identifiers redacted](images/02a-entra-application-overview.png)

The redirect URI must exactly match the generated ChatGPT Callback URL, including its path. If necessary, add or correct it later under **Authentication**, using the **Web** platform.

## 4. Configure the Fabric Data Agent API permission

In the Entra application:

1. Select **API permissions**.
2. Select **Add a permission**.
3. Under **Microsoft APIs**, choose **Power BI Service**.

![Select the Power BI Service API](images/03-entra-select-power-bi-service.png)

4. Choose **Delegated permissions**, not Application permissions.
5. Search for and select `DataAgent.Execute.All` (Execute data agents).
6. Select **Add permissions**.

![Select the DataAgent.Execute.All delegated permission](images/04-entra-data-agent-delegated-permission.png)

The application's configured permissions should now include:

| API | Permission | Type |
| --- | --- | --- |
| Microsoft Graph | User.Read | Delegated |
| Power BI Service | DataAgent.Execute.All | Delegated |

`User.Read` is the default Graph permission present in this registration. No additional broad Fabric permissions were added in this experiment.

![Configured OAuth API permissions](images/05-entra-configured-permissions.png)

In the tested tenant, `DataAgent.Execute.All` showed **Admin consent required: No**, and the connection was successfully authorized using the signed-in user's consent. Other tenant policies may require an administrator to grant consent. If the sign-in flow requires admin approval, ask the appropriate administrator to review the requested permission.

Delegated access means the MCP calls use the signed-in user's identity and remain subject to the user's Fabric permissions and data security rules.

## 5. Create the OAuth client secret

1. In the app registration, select **Certificates & secrets**.
2. Open **Client secrets** and select **New client secret**.
3. Provide a description, for example `ChatGPT MCP OAuth`.
4. Choose an expiry period. The proof of concept used 90 days.
5. Select **Add**.

![Add a client secret for the ChatGPT OAuth client](images/06-entra-create-client-secret.png)

Immediately copy the new secret's **Value**, not the **Secret ID**. Entra only shows the value at creation time.

![Client secret Value and Secret ID fields, with values redacted](images/06a-entra-client-secret-value.png)

> Never commit the client secret, access tokens, refresh tokens, or live authentication screenshots to GitHub. Store the secret securely, enter it directly in ChatGPT, rotate it before expiry, and revoke the old secret when it is no longer needed.

## 6. Complete the advanced OAuth settings in ChatGPT

Return to the previously opened **Add custom MCP server > Advanced OAuth settings** dialog.

### Client registration and scopes

Use the following configuration:

| Field | Value |
| --- | --- |
| Registration method | User-Defined OAuth Client |
| Callback URL | Leave unchanged; it is registered in Entra |
| OAuth client ID | Application (client) ID from Entra |
| OAuth client secret | The secret Value from Entra |
| Token endpoint auth method | `client_secret_post` |
| Default scopes | Select `https://api.fabric.microsoft.com/.default` |
| Base scopes | `offline_access` |
| PKCE | Enable Server supports PKCE (S256) |
| OIDC enabled | Enabled |

The `offline_access` scope requests refresh-token support. The Fabric scope targets the Fabric API, while the Entra application registration defines the delegated permissions requested for that resource.

### OAuth endpoints

The endpoint and resource values below were discovered automatically by ChatGPT. Leave them as discovered for this configuration, rather than replacing them unnecessarily.

| Field | Discovered value |
| --- | --- |
| Auth URL | `https://login.microsoftonline.com/organizations/oauth2/v2.0/authorize` |
| Token URL | `https://login.microsoftonline.com/organizations/oauth2/v2.0/token` |
| Registration URL | Empty |
| Authorization server base | `https://login.microsoftonline.com/organizations/v2.0` |
| Resource | `https://api.fabric.microsoft.com` |

For OpenID Connect (OIDC), keep the discovered configuration URL, userinfo endpoint, and advertised supported scopes (`openid`, `profile`, `email`, and `offline_access`).

## 7. Create the plugin and authorize the connection

1. Return to the main **Add custom MCP server** dialog.
2. Review the risk warning and select **I understand and want to continue** if you trust the server and accept the connection.
3. Select **Create as a plugin**.
4. When Microsoft prompts for authentication, sign in with the organizational identity that has access to the published Fabric Data Agent.
5. Review the requested delegated permissions and complete consent if prompted.
6. Verify that the custom plugin is created and the Fabric Data Agent MCP tool is discovered.

Install or enable the resulting plugin if ChatGPT presents that additional step.

The connection is now available for use in ChatGPT conversations.

## 8. Test from ChatGPT

Start a new ChatGPT conversation. Type `@` in the prompt box and select **SaaS Analytics - Fabric**.

Use a business question that has already been validated against the Fabric agent, for example:

```text
Compare Preliminary ARR, True ARR, and Backdated ARR as of September 30, 2026.
```

Verify that ChatGPT calls the Fabric agent and that the returned metrics match the independently validated business results. For subsequent questions that require fresh data, select or mention the plugin again as needed.

When comparing agent performance, distinguish the original user prompt, the MCP tool input, the Fabric agent's returned response, and ChatGPT's final interpretation. The final ChatGPT answer is not necessarily an unchanged copy of the Fabric agent response, so it is not sufficient evidence by itself for diagnosing an agent error.

## Experiment: Native Fabric Agent vs ChatGPT via MCP

After establishing the connection, the same published Semantic Views Data Agent was used as the analytical data source for ChatGPT. The goal was to explore whether an external conversational interface could enhance business interpretation and presentation while retaining Fabric as the source of governed metrics.

### Experimental approach

- Native Fabric reference: interactive business-question tests of the Semantic Views Data Agent, including analytical reasoning and chart generation.
- ChatGPT via MCP, first session: the same business-question sequence explored through the external interface.
- ChatGPT via MCP, second session: the 17 questions repeated in a new conversation with explicit analytical collaboration instructions. ChatGPT was instructed to preserve Fabric's numerical results and business definitions, avoid prior conversation context and external data, ask for additional data when needed, and clearly identify additional calculations and interpretation.

The questions cover Bookings, ARR scenarios, student engagement, executive cross-domain analytics, financial reasoning, fiscal-year-end reporting and account knowledge. These tests assess the user-facing analytical experience rather than a new automated accuracy score.

### Example outputs from the second session

**Executive business overview**

ChatGPT combines the agent's returned key metrics into an executive KPI summary and presents additional comparisons within the conversation.

![Executive business overview in ChatGPT using the Fabric Data Agent](images/07-mcp-executive-kpi-overview.png)

**Bookings analysis**

Monthly results returned by the agent are presented alongside a quarterly breakdown clearly identified as derived calculations.

![Monthly bookings and derived quarterly performance in ChatGPT](images/08-mcp-bookings-analysis.png)

The accompanying interpretation separates Fabric Data Agent findings from additional analytical insights and provides an executive takeaway.

![Fabric Data Agent findings and additional analytical insights](images/09-mcp-bookings-interpretation.png)

These examples demonstrate the complementary roles of Fabric as the governed analytical source and ChatGPT as a presentation and analytical collaboration layer. They do not establish that MCP improves the underlying Fabric query engine or guarantees numerical correctness. When reviewing an answer, preserve the distinction between Fabric's returned data, calculations based on that data, and ChatGPT's interpretation.

### Complete experimental evidence

- [Direct Fabric Semantic Views Data Agent manual tests](../docs/evidence/06-semantic-views-agent-manual-tests.docx)
- [First ChatGPT MCP test session](../docs/archive/Microsoft%20Fabric%20Semantic%20Views%20Agent%20via%20ChatGPT.docx)
- [Second ChatGPT MCP test session, including the collaboration framework](../docs/archive/Microsoft%20Fabric%20Semantic%20Views%20Agent%20via%20ChatGPT%20v2.docx)
- [Original Entra ID setup evidence](../docs/archive/MCP%20server%20Entra%20ID%20setup.docx)
- [Evaluation methodology](../evaluation/README.md)

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| DCR or CIMD is unavailable | Expected for this Fabric Data Agent MCP endpoint. Use a user-defined OAuth client. |
| OAuth redirect URI mismatch | Compare the exact ChatGPT Callback URL with the Web redirect URI registered in Entra. |
| OAuth client authentication fails | Check the application client ID, secret Value, secret expiration, and `client_secret_post` setting. |
| API authorization or consent fails | Check the delegated `DataAgent.Execute.All` permission, correct tenant, user consent policy, and Fabric item permissions. |
| Tool discovery or invocation fails | Confirm the MCP URL is correct, the agent is published, and the Fabric capacity is active. Check network restrictions and source access. |
| Connection worked but later stopped | Check secret expiration and refresh-token support. Rotate the secret and update or reconnect the plugin as needed. |
| ChatGPT answers without calling Fabric | Explicitly select the plugin and check that the discovered tool is enabled. |

## Security and operational notes

- Use a dedicated Entra application for the integration and restrict access according to organizational requirements.
- The MCP endpoint exposes the published agent, not changes that exist only in a draft.
- A valid OAuth connection does not grant access beyond the applicable Fabric identity and source permissions.
- Data Agent responses are sent outside Fabric to ChatGPT. Review data sensitivity, residency, and organizational policies before connecting production data.
- Pause test capacity when it is no longer needed, if appropriate for the environment. The published agent will not be usable while its required capacity is paused.

## References

- [Microsoft Learn: Data agent as Model Context Protocol server](https://learn.microsoft.com/fabric/data-science/data-agent-mcp-server)
- [Microsoft Learn: Connect agents to Microsoft Fabric with Fabric IQ (Data Agent delegated permission)](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/fabric-iq)
- [Microsoft Learn: Microsoft identity platform and OAuth 2.0 authorization code flow](https://learn.microsoft.com/en-us/entra/identity-platform/v2-oauth2-auth-code-flow)
- [OpenAI Developers: Add custom MCP server](https://developers.openai.com/api/docs/guides/custom-mcp-server)
- [OpenAI Developers: Connect and test your plugin](https://developers.openai.com/plugins/deploy/connect-chatgpt)
