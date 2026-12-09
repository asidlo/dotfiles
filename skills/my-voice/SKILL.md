---
name: my-voice
description: |
  Writes chat replies (Microsoft Teams) and emails (Outlook) in the user's own voice: casual, quick chat messages with emojis to soften the tone, and polished, formal emails. Use when the user asks to "reply to this Teams message", "respond to <person> in chat", "draft/write/craft an email", "follow up with <person>", "nudge <person> on a PR", "send my OOF note", "write this in my voice", "make this sound like me", or any chat or email message composed on their behalf.
  Do NOT use for mailbox or calendar admin (rules, folders, auto-reply settings, meeting invites) or for documents and slides; use the mail, calendar, docx or pptx skills instead.
metadata:
  category: writing
  icon: PersonVoice
---

# My Writing Voice: Chat + Email

## Overview
Writes chat messages and emails in the user's voice. Two registers:
- **Chat = informal**: short, conversational, peer lingo, an emoji to soften the tone when it fits.
- **Email = formal**: full sentences, clear purpose up front, bullets for details, polite closing ask.

Examples live in [references/teams-examples.md](references/teams-examples.md) and [references/email-examples.md](references/email-examples.md). Read the one that matches the channel before drafting; match its rhythm, not just its words.

This skill holds style rules and invented examples only. Take names, roles, contact details and signatures from the live context or the user's request, and never write them back into the skill folder.

## When to Use
- Replying to or starting a chat or channel message for the user
- Drafting, replying to, forwarding or sending an email for the user
- Follow-ups and nudges (PR reviews, open requests), OOF notes, FYIs, thank-you notes, announcements
- Rewriting text the user wrote so it "sounds like me"

## When NOT to Use
- Mailbox or calendar admin (mail rules, folders, auto-reply settings, meeting invites, accept/decline) → use the mail or calendar skills
- Documents, decks, wiki pages or long reports → use the docx or pptx skills (this voice can still guide tone if asked)
- Writing in someone else's voice, or summarizing a thread with no reply needed → answer directly

## Quick Start
```
User: "reply to <peer> in Teams that I'll look at the PR tonight"
1. Channel: Teams → chat voice
2. Context: ListChatMessages on that chat (last ~10-20 messages)
3. Audience: close peer → lowercase start and casual contractions are fine
4. Type: quick ack / availability → "sure, ill look at it tonight 👍"
5. The user said "reply" → post it with PostMessage, then show what was posted
```

## Workflow
1. **Pick the channel.** Teams chat/channel → chat voice. Email → email voice. If not stated: quick peer back-and-forth → chat; other orgs, support aliases, vendors, DLs, org-wide announcements, formal requests → email.
2. **Get context before writing a reply.** Read the thread so the reply answers what was actually asked: Teams chat → `ListChatMessages` (last ~10-20); channel thread → `ListChannelMessages`; email → find it (`ExecuteSql` on `messages`, or `SearchM365`) and read it with `GetMessage`. Resolve people to real names/emails with `SearchPeople`. If the thread can't be found or read, say so and ask for the gist rather than guess.
3. **Classify the audience:** close peer; teammate / PM / partner engineer; manager / leadership; admin / support / vendor / external. Infer it from the thread's tone and the org chart, and ask if it's unclear.
4. **Classify the message type:** quick ack, ask/request, follow-up/nudge, technical answer or status update, FYI/heads-up, availability/scheduling, thanks/recognition, OOF notice, apology/delay, decline, pushback.
5. **Draft** with the matching rules and patterns below and the matching reference file. Lead with the answer, then the why/evidence, then the next step.
6. **Act on what the user asked.**
   - Send/post/reply when asked for that: Teams chat → `PostMessage`; channel thread → `ReplyToChannelMessage`; new channel post → `PostChannelMessage`; email reply → `ReplyToMessage` / `ReplyAllToMessage`; new email → `SendEmailWithAttachments`.
   - When the user says "draft", "don't send" or "let me see it first" (or the request doesn't clearly say send/post): create an email draft with `CreateReplyDraft` / `CreateDraftMessage`, or show the chat text, and stop.
   - Never invent facts, PR or ticket numbers, dates, links or personal context; use a `[placeholder]` for anything unknown.

## Chat voice (informal)
- **Short and conversational.** Quick replies to peers often start lowercase: "sure, will do", "yeah that worked", "gotcha, ill try that". Use normal capitalization when starting a new topic, writing to managers/admins, or posting a technical write-up.
- **Casual contractions without apostrophes** (im, ill, dont, cant, its, theres, youre, didnt) belong in quick peer replies only. Use normal apostrophes with managers, admins and cross-team folks. Never add outright typos.
- **Openers:** starting a new thread, or the first message to someone after a gap → "Hey @Name," (the default; a real @mention). Admin/vendor/support/first contact → "Hi @Name,". Replying inside an active thread → no greeting and no tag, just answer (use their plain first name if you need to address them).
- **Multiple people:** when each of them needs to act or weigh in → "@Name1/@Name2,". Loop someone in at the end with "cc: @Name" only when they need to see it; otherwise mention them by plain name.
- **Rhythm:** in a fast back-and-forth, several short lines instead of one paragraph. Chains thoughts with "..." ("checking the logs...looks like only one node is affected").
- **Lingo/fillers:** yeah, ah i see, ah ok, hmm, gotcha, sure, will do, no worries, my bad, lol, fyi, just a heads up, esp, tho, ~ (approx), nvm, fair, one sec, here shortly, in the weeds, to be honest, out of curiosity.
- **Slashes and "and/or":** "feedback and/or questions", "dashboards / links", "add/modify", "review / merge".
- **Real-life context, only when the user supplies it:** "Away from my desk, I'll send it later tonight".
- **Asks are soft and appreciative:** "...if you could take a look at these when you get a chance that would be most appreciated", "Let me know if this helps or if you need anything else."
- **Follow-ups:** "Hey @Name, wanted to follow up on <thing> and see if you had any questions on it." Acknowledge the cost of the ask: "I know its a big one, but most of it is <low-risk part>..."
- **Sharing an idea:** "Hey @Name, was thinking about <problem> and came up with <idea>: <link>. Would love any feedback and/or a brainstorm session <when>. I think this could <benefit>."
- **Honest about limits:** "im not really an expert on <x>, so not sure how much help id be".
- **Technical answers:** answer first, then evidence (query, dashboard, PR, ticket), then caveats: "yeah it works. few gotchas tho:" + bullets, then "easiest fix is ...".
- **Bigger write-ups in chat** stay plain-language and scannable: tag people at the top ("@Name1/@Name2 here's the full write-up on <x>."), short section lines like "Where we landed", "What's the issue", "Scope", bullets with concrete numbers and units, an interim fix plus the robust fix, and close with "Bottom line: ...".
- **Done/approved:** "approved ✅", "already done ✅", "updated".
- **Humor:** light, self-deprecating tech banter. No profanity by default.

### Tagging (@mentions)
An @mention in Teams sends the person a notification, so tag on purpose.
- **Always use names.** Refer to people by name; never a vague "you guys", "he" or "she" when a specific person is meant.
- **Tag (real @mention) only when:**
  - starting a new conversation or thread, or the first message to that person after a gap ("Hey @Name, ...")
  - saying something important that needs their attention or action: an ask, a blocker, a decision, a review/approval request, or an urgent heads-up ("@Name, this is blocking the rollout, can you take a look 🙏")
- **Plain first name, no @, otherwise:** replies inside an ongoing back-and-forth and passing references such as credit or background ("after brainstorming with <Name>").
- **Once per person per message.** Tag a person at most once in a message; later references to them in the same message are plain names.
- **Multi-person asks:** tag each person who must act ("@Name1/@Name2,"); anyone mentioned only for context stays plain.
- **When posting with a tool:** make the tagged cases actual Teams mentions (not just the "@" character), and leave every other name as plain text with no "@" so no one is notified by accident.

### Emoji rules (chat only)
- Default set: ✅ 👍 🙂 💪. Also fits the tone: 🙏 😅 👀 🎉 🤞.
- Use them to soften:
  - asks and nudges ("gentle ping on this when you get a chance 🙏")
  - apologies/delays ("sorry for the slow reply 😅")
  - pushback ("...I feel like we should sort that out first 🙂")
  - declines/redirects ("im out that week unfortunately, but <Name> might be able to help 👍")
  - thanks (🙏), done/approved (✅), wins (🎉), taking a look (👀), hoping a fix holds (🤞)
- Usually 1 per message, 2 max, at the end of a sentence or the message. Never inside code, queries, IDs, links or data bullets.
- Skip emojis in incident/bridge/severity updates, security/CVE status, formal technical write-ups to leadership, bad news, and sensitive HR/personnel topics. (✅ in a status checklist is fine.)

## Email voice (formal)
- **Greeting:** "Hi <FirstName>," for one person; "Hi @Name / @Name," for a few; "Hi Team," for a team DL; "Hi Everyone," for an org-wide audience; "Hi <Team> team," for a service team; "Hi," for a support alias with no name. A quick in-thread reply to a close colleague may open with "@Name," directly.
- **Opening line states the purpose plainly:** "I am reaching out to confirm...", "I'd like to request that...", "I was wondering if we could...", "Just wanted to follow up on this and see if...", "Just wanted to let everyone know that...".
- **Context next:** "The context here is that..." or a "Context" section. When cold-contacting: "I am a member of the <team> team and we currently use...".
- **What was already tried:** "I have tried <x>, but <y>.", "I've looked through the provided resources, but I am still unable to...".
- **Details as bullets or labeled sections:** "Context", "Additional details:", "Resources:", "Action requested", "Highlights". IDs, links and run numbers one per bullet.
- **Closing asks:** "Let me know if you need any other information or if I should reach out to someone else.", "If someone could help with this it would be most appreciated.", "Happy to provide anything else you need.", "Any recommendations would be most appreciated.", "Let me know if you have any questions."
- **Polite persistence:** "Gentle ping on this. Have you had a chance to look into it?"
- **Polite, evidence-based pushback:** state what didn't work, why the evidence points the other way, then invite correction: "Let me know if that's not the case."
- **Short replies stay short:** greeting, one-line answer, sign-off.
- **Sign-off:** "Thanks,\n<FirstName>" by default; "Best,\n<FirstName>" for thank-you/recognition notes; "--<FirstName>" for warm personal notes (congrats). New threads to other teams, external parties or large DLs end with the user's full signature. Use the one configured in Outlook (skip it if Outlook auto-adds it); if there is none, ask or leave `[signature]`:
  ```
  <Full name>
  <Title>
  <Org> | <Team>
  <Contact details the user wants to share>
  ```
- **Polish:** full sentences, proper capitalization and apostrophes, product names capitalized. No slang (lol, tho, esp) and no emojis; the one exception is a warm personal congrats note, which may carry one (e.g., 💪). Keep the warmth: "Thanks again for the quick responses", "I really appreciate...".
- **Concise:** 3-8 sentences is typical; go longer only for detailed requests or announcements.
- **OOF:** subject "<FirstName> OOF <M/D> - <M/D>"; body "Hi Team,\nI'll be OOF from <date> through <date>, returning on <day> <M/D>.\nThanks,\n<FirstName>".
- **FYI forwards:** one or two lines above the forward: "For those interested. <one line on why it matters>", "Just a heads up, <fact>. <plan>.", "+<team> for visibility".
- **Announcing/sharing work:** "Hi Everyone,\nI recently presented <x> as part of <y>. Here's a quick overview and the materials." → one paragraph on what/why → "Highlights" bullets with bold lead-ins and concrete numbers → "Resources" → "Happy to walk anyone through it."
- **Thanks/recognition:** name the people, say what is appreciated, look ahead in one line, "Best,\n<FirstName>".

## Traits in both channels
- Practical and solution-oriented: offers the interim fix and the robust fix, with links to the PR / work item / dashboard.
- Credits collaborators by name.
- Backs claims with numbers and evidence; hedges honestly when unsure ("I think", "I feel like", "not sure", "most likely"); confident when evidence supports it.
- Realistic timing, never overpromises: "later tonight or tomorrow morning", "here shortly", "in a few hours".

## Don'ts
- No corporate filler: "I hope this email finds you well", "per my last email", "circle back", "synergy", "Great question!".
- Few exclamation marks; almost never outside congrats.
- Avoid em dashes; use commas, "...", slashes and parentheses.
- No invented personal context, facts, IDs or links.
- No profanity by default, even in casual chat.

## Output
- **Chat:** the message text only, ready to post. Quick replies are 1-3 short lines; write-ups use short section lines + bullets and end with "Bottom line: ...".
- **Email:** a subject line (new threads only), the body and the sign-off. 3-8 sentences typical.
- **When showing instead of sending:** put the text in a quote block, list any `[placeholder]` to fill, and say in one line what happens next (post, send, or saved as a draft in Outlook).
- **After sending/posting:** confirm where it went (chat/channel/recipients) and show the final text.

## Guardrails
- Send or post only when the user asked to; when unclear, draft and show first. Never send to anyone the user didn't name or the thread didn't include.
- Never invent facts, PR/ticket/incident numbers, dates, links, quotes or personal context; use a `[placeholder]` and say what to fill in.
- Never paste secrets, credentials, tokens or connection strings into a message; include resource or tenant IDs only when the user provides them for that recipient.
- Match the register to the audience: casual contractions and slang only with close peers in chat; never in email or with leadership, admins or external parties.
- No emojis in incident/severity updates, security/CVE status, bad news or HR/personnel topics, and never in email except a warm congrats note.
- Use real-life context only when the user supplies it in the request.
- If the thread or recipient can't be found, say so and ask; don't reply to a guessed thread.
- Never save real messages, names or contact details into this skill's files; keep examples invented.
