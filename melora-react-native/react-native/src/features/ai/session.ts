import { useSyncExternalStore } from 'react';

import { greeting, mockAnswer, type AIChatImage, type AIChatMessage, type AIPersona } from './models';

/** Delay before the first word of a reply, and between words (mock streaming). */
const THINKING_MS = 900;
const WORD_MS = 55;

let nextId = 0;
const makeId = () => `m${Date.now().toString(36)}-${nextId++}`;

export type AIChatSnapshot = { messages: AIChatMessage[]; isReplying: boolean };

/**
 * Holds one conversation and streams mock replies word by word.
 * Swap `mockAnswer` for a real LLM client to power it with live answers.
 */
export class AIChatSession {
  readonly persona: AIPersona;
  private snapshot: AIChatSnapshot;
  private listeners = new Set<() => void>();
  private timers: ReturnType<typeof setTimeout>[] = [];

  constructor(persona: AIPersona) {
    this.persona = persona;
    this.snapshot = { messages: AIChatSession.seed(persona), isReplying: false };
  }

  private static seed(persona: AIPersona): AIChatMessage[] {
    if (persona.history.length === 0) {
      return [{ id: makeId(), role: 'assistant', text: greeting(persona), dayLabel: 'Today' }];
    }
    return persona.history.map((s) => ({ id: makeId(), role: s.role, text: s.text, dayLabel: s.dayLabel }));
  }

  subscribe = (listener: () => void) => {
    this.listeners.add(listener);
    return () => {
      this.listeners.delete(listener);
    };
  };

  getSnapshot = () => this.snapshot;

  get messages() {
    return this.snapshot.messages;
  }

  get isReplying() {
    return this.snapshot.isReplying;
  }

  private set(next: Partial<AIChatSnapshot>) {
    this.snapshot = { ...this.snapshot, ...next };
    this.listeners.forEach((l) => l());
  }

  /** Sends a user message and streams the reply. */
  send(text: string) {
    const prompt = text.trim();
    if (!prompt || this.isReplying) return;
    const turn = this.messages.length;
    this.set({ messages: [...this.messages, { id: makeId(), role: 'user', text: prompt }] });
    this.reply(prompt, turn);
  }

  /** Sends a photo (from the library or the camera) and streams a reply to it. */
  sendImage(image: AIChatImage) {
    if (this.isReplying) return;
    this.set({ messages: [...this.messages, { id: makeId(), role: 'user', text: '', image }] });
    this.reply('photo', this.messages.length);
  }

  private reply(prompt: string, turn: number) {
    const words = mockAnswer(prompt, this.persona, turn).split(' ');
    this.set({
      messages: [...this.messages, { id: makeId(), role: 'assistant', text: '', isStreaming: true }],
      isReplying: true,
    });
    words.forEach((word, index) => {
      this.timers.push(
        setTimeout(() => this.updateLast((m) => ({ ...m, text: index === 0 ? word : `${m.text} ${word}` })), THINKING_MS + index * WORD_MS),
      );
    });
    this.timers.push(
      setTimeout(() => {
        this.timers = [];
        this.updateLast((m) => ({ ...m, isStreaming: false }), false);
      }, THINKING_MS + words.length * WORD_MS),
    );
  }

  private updateLast(change: (m: AIChatMessage) => AIChatMessage, isReplying = true) {
    const messages = this.messages.slice();
    const last = messages[messages.length - 1];
    if (!last) return;
    messages[messages.length - 1] = change(last);
    this.set({ messages, isReplying });
  }

  /** Stops any in-flight reply. */
  cancel() {
    if (!this.isReplying) return;
    this.timers.forEach(clearTimeout);
    this.timers = [];
    this.updateLast((m) => ({ ...m, isStreaming: false }), false);
  }

  /** Clears the conversation back to its opening messages. */
  reset() {
    this.timers.forEach(clearTimeout);
    this.timers = [];
    this.set({ messages: AIChatSession.seed(this.persona), isReplying: false });
  }
}

const sessions = new Map<string, AIChatSession>();

/** The shared session for a persona, so the chat and voice screens show one conversation. */
export function sessionFor(persona: AIPersona): AIChatSession {
  let session = sessions.get(persona.id);
  if (!session) {
    session = new AIChatSession(persona);
    sessions.set(persona.id, session);
  }
  return session;
}

/** Subscribes a component to a session's messages. */
export function useChatSession(session: AIChatSession): AIChatSnapshot {
  return useSyncExternalStore(session.subscribe, session.getSnapshot, session.getSnapshot);
}
