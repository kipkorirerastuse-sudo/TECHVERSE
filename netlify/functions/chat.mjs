const headers = { 'Content-Type': 'application/json', 'Access-Control-Allow-Origin': '*', 'Access-Control-Allow-Headers': 'Content-Type', 'Access-Control-Allow-Methods': 'POST, OPTIONS' };
export default async (request) => {
  if (request.method === 'OPTIONS') return new Response('', { status: 204, headers });
  if (request.method !== 'POST') return Response.json({ error: 'Method not allowed' }, { status: 405, headers });
  const key = Netlify.env.get('OPENAI_API_KEY');
  if (!key) return Response.json({ error: 'AI service is not configured' }, { status: 503, headers });
  try {
    const { message } = await request.json();
    if (typeof message !== 'string' || !message.trim() || message.length > 1200) return Response.json({ error: 'Message must be 1–1200 characters' }, { status: 400, headers });
    const upstream = await fetch('https://api.openai.com/v1/responses', { method: 'POST', headers: { 'Authorization': `Bearer ${key}`, 'Content-Type': 'application/json' }, body: JSON.stringify({ model: Netlify.env.get('OPENAI_MODEL') || 'gpt-4.1-mini', instructions: 'You are the concise, friendly TECHVERSE website assistant. Help with the site, its projects, and general technology questions. Do not claim to access accounts, track devices, or perform real transactions. For private contact, direct users to the WhatsApp link on the site.', input: message, max_output_tokens: 280 }) });
    if (!upstream.ok) return Response.json({ error: 'The AI service could not respond' }, { status: 502, headers });
    const result = await upstream.json();
    const reply = (result.output || []).flatMap(item => item.content || []).filter(item => item.type === 'output_text').map(item => item.text).join('\n').slice(0, 1800);
    return Response.json({ reply: reply || 'I could not form a reply just now.' }, { headers });
  } catch { return Response.json({ error: 'Invalid request' }, { status: 400, headers }); }
};
