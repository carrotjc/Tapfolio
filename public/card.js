// Tapfolio public portfolio page.
//
// The sticker holds a link like https://tapfolio-cd6af.web.app/card/<id>.
// This script takes <id> from the address, reads that ONE portfolio from
// Cloud Firestore (its public REST address), and fills in the page.
//
// Safety: every value is inserted with textContent (never innerHTML), so
// text typed into a portfolio can never run as code on this page.
// Links are only made clickable when they are http(s), mailto or tel.

'use strict';

const PROJECT_ID = 'tapfolio-cd6af';
const FIRESTORE_URL =
  'https://firestore.googleapis.com/v1/projects/' + PROJECT_ID +
  '/databases/(default)/documents/cards/';

// Firestore's automatic ids are 20 letters/numbers. Anything else is a
// bad link, so we do not even ask the database.
const ID_PATTERN = /^[A-Za-z0-9]{1,40}$/;

const $ = (id) => document.getElementById(id);

document.addEventListener('DOMContentLoaded', start);

async function start() {
  const id = idFromAddress();
  if (!id) {
    showError('Portfolio not found', 'This link is not a valid Tapfolio link.');
    return;
  }

  let response;
  try {
    response = await fetch(FIRESTORE_URL + encodeURIComponent(id));
  } catch (_) {
    showError('No connection', 'Check your internet connection and try again.');
    return;
  }

  if (response.status === 404) {
    showError('Portfolio not found', 'This sticker does not point to a portfolio anymore.');
    return;
  }
  if (!response.ok) {
    showError('Could not load', 'Something went wrong. Please try again later.');
    return;
  }

  let card;
  try {
    card = readCard(await response.json());
  } catch (_) {
    card = null;
  }
  if (!card || !card.fullName) {
    showError('Portfolio not found', 'This portfolio has no data.');
    return;
  }
  showCard(card);
}

/// "/card/abc123" -> "abc123", or null when the address is wrong.
function idFromAddress() {
  const parts = window.location.pathname.split('/').filter(Boolean);
  if (parts.length !== 2 || parts[0] !== 'card') return null;
  let id;
  try {
    id = decodeURIComponent(parts[1]);
  } catch (_) {
    return null; // broken address, e.g. a lone "%"
  }
  return ID_PATTERN.test(id) ? id : null;
}

/// Firestore's REST answer -> a plain object. Every value is checked,
/// so missing or wrong fields simply become empty.
function readCard(doc) {
  const fields = (doc && doc.fields) || {};
  const text = (name) => {
    const value = fields[name];
    return value && typeof value.stringValue === 'string' ? value.stringValue.trim() : '';
  };

  const links = [];
  const values = fields.links && fields.links.arrayValue && fields.links.arrayValue.values;
  if (Array.isArray(values)) {
    for (const item of values.slice(0, 5)) {
      const map = item && item.mapValue && item.mapValue.fields;
      if (!map) continue;
      const title = map.title && typeof map.title.stringValue === 'string' ? map.title.stringValue.trim() : '';
      const url = map.url && typeof map.url.stringValue === 'string' ? map.url.stringValue.trim() : '';
      if (title && url) links.push({ title, url });
    }
  }

  return {
    fullName: text('fullName'),
    title: text('title'),
    organization: text('organization'),
    email: text('email'),
    phone: text('phone'),
    website: text('website'),
    bio: text('bio'),
    links,
  };
}

function showCard(card) {
  document.title = card.fullName + ' · Tapfolio';

  $('initials').textContent = initials(card.fullName);
  $('full-name').textContent = card.fullName;

  const headline = [card.title, card.organization].filter(Boolean).join(' · ');
  setOptionalText($('headline'), headline);
  setOptionalText($('bio'), card.bio);

  const contacts = $('contacts');
  if (card.email) contacts.appendChild(contactButton('Email', card.email, 'mailto:' + card.email));
  if (card.phone) contacts.appendChild(contactButton('Call', card.phone, 'tel:' + card.phone.replace(/[^\d+]/g, '')));
  if (card.website) contacts.appendChild(contactButton('Website', shortUrl(card.website), card.website));

  if (card.links.length > 0) {
    const list = $('links');
    for (const link of card.links) {
      const item = document.createElement('li');
      item.appendChild(linkRow(link.title, link.url));
      list.appendChild(item);
    }
    $('links-section').hidden = false;
  }

  $('save-contact').addEventListener('click', () => saveContact(card));

  $('loading').hidden = true;
  $('card').hidden = false;
}

function showError(title, message) {
  $('error-title').textContent = title;
  $('error-message').textContent = message;
  $('loading').hidden = true;
  $('error').hidden = false;
}

function setOptionalText(element, value) {
  if (!value) return;
  element.textContent = value;
  element.hidden = false;
}

/// A link is only clickable when it is safe: http(s), mailto or tel.
/// (Blocks "javascript:" links typed into a portfolio.)
function safeHref(url) {
  try {
    const parsed = new URL(url);
    return ['http:', 'https:', 'mailto:', 'tel:'].includes(parsed.protocol) ? parsed.href : null;
  } catch (_) {
    return null;
  }
}

function contactButton(label, value, url) {
  const href = safeHref(url);
  const element = document.createElement(href ? 'a' : 'div');
  element.className = 'contact';
  if (href) {
    element.href = href;
    if (href.startsWith('http')) {
      element.target = '_blank';
      element.rel = 'noopener noreferrer';
    }
  }
  const small = document.createElement('span');
  small.className = 'contact-label';
  small.textContent = label;
  const big = document.createElement('span');
  big.className = 'contact-value';
  big.textContent = value;
  element.append(small, big);
  return element;
}

function linkRow(title, url) {
  const href = safeHref(url);
  const element = document.createElement(href ? 'a' : 'div');
  element.className = 'link';
  if (href) {
    element.href = href;
    element.target = '_blank';
    element.rel = 'noopener noreferrer';
  }
  const text = document.createElement('span');
  text.className = 'link-text';
  const name = document.createElement('span');
  name.className = 'link-title';
  name.textContent = title;
  const address = document.createElement('span');
  address.className = 'link-url';
  address.textContent = shortUrl(url);
  text.append(name, address);
  const arrow = document.createElement('span');
  arrow.className = 'pill-arrow small';
  arrow.setAttribute('aria-hidden', 'true');
  arrow.textContent = '↗';
  element.append(text, arrow);
  return element;
}

/// "Alex Rivera" -> "AR"
function initials(name) {
  const words = name.split(/\s+/).filter(Boolean);
  const letters = words.length > 1 ? words[0][0] + words[words.length - 1][0] : (words[0] || '?').slice(0, 2);
  return letters.toUpperCase();
}

/// "https://www.example.com/me/" -> "example.com/me"
function shortUrl(url) {
  return url.replace(/^https?:\/\//, '').replace(/^www\./, '').replace(/\/$/, '');
}

/// Downloads a .vcf file, so the visitor can add the person to Contacts.
function saveContact(card) {
  // vCard needs \ , ; and new lines escaped.
  const esc = (value) => value.replace(/\\/g, '\\\\').replace(/,/g, '\\,').replace(/;/g, '\\;').replace(/\r?\n/g, '\\n');
  const lines = ['BEGIN:VCARD', 'VERSION:3.0', 'FN:' + esc(card.fullName)];
  if (card.organization) lines.push('ORG:' + esc(card.organization));
  if (card.title) lines.push('TITLE:' + esc(card.title));
  if (card.email) lines.push('EMAIL:' + esc(card.email));
  if (card.phone) lines.push('TEL:' + esc(card.phone));
  if (card.website) lines.push('URL:' + esc(card.website));
  if (card.bio) lines.push('NOTE:' + esc(card.bio));
  lines.push('END:VCARD');

  const file = new Blob([lines.join('\r\n')], { type: 'text/vcard' });
  const link = document.createElement('a');
  link.href = URL.createObjectURL(file);
  link.download = card.fullName.replace(/[^\w ]+/g, '').trim().replace(/\s+/g, '_') + '.vcf';
  document.body.appendChild(link);
  link.click();
  link.remove();
  setTimeout(() => URL.revokeObjectURL(link.href), 1000);
}
