export class AblyService {
  private apiKey: string;

  constructor(apiKey: string) {
    this.apiKey = apiKey;
  }

  async publish(channel: string, event: string, data: unknown): Promise<void> {
    const [keyId, keySecret] = this.apiKey.split(':');
    const auth = btoa(`${keyId}:${keySecret}`);

    const response = await fetch(
      `https://rest.ably.io/channels/${encodeURIComponent(channel)}/messages`,
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Basic ${auth}`,
        },
        body: JSON.stringify({ name: event, data }),
      },
    );

    if (!response.ok) {
      console.error('Ably publish error:', await response.text());
    }
  }

  async createTokenRequest(clientId: string): Promise<unknown> {
    const [keyId, keySecret] = this.apiKey.split(':');
    const auth = btoa(`${keyId}:${keySecret}`);

    const response = await fetch(
      `https://rest.ably.io/keys/${keyId}/requestToken`,
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Basic ${auth}`,
        },
        body: JSON.stringify({
          clientId,
          capability: {
            'telecomchat:*': ['subscribe', 'publish', 'presence'],
          },
        }),
      },
    );

    if (!response.ok) {
      throw new Error('Failed to create Ably token');
    }

    return response.json();
  }
}
