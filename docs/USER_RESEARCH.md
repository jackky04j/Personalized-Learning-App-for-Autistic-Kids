# User Research

**Research status:** Desk-research synthesis and proposed study plan  
**Updated:** 2026-12-30

## Important status note

No interview transcripts, participant observations, survey results, or usability-study data were supplied with this repository. This document therefore does **not** report completed field research, quote participants, or claim that the product has been validated. It records product hypotheses, summarizes a small set of public sources, and proposes how to validate the design responsibly.

The role descriptions below are working design lenses, not evidence-based personas or profiles of actual people.

## 1. Research purpose

Understand whether Pippo Learn's first-run setup, sensory controls, learning steps, and guardian progress views are understandable and comfortable for the people who may use them. The research should discover barriers and preferences rather than attempt to establish a universal profile of autistic learners.

### Questions to investigate

1. Which parts of setup help or hinder a child and guardian in starting a first activity?
2. Which audio, motion, contrast, text, and pacing options should be easy to discover and change?
3. Does the four-stage lesson make the next action clear, and can a learner pause, repeat, or leave without pressure?
4. Does tracing feedback feel understandable and encouraging across different motor abilities?
5. What information is genuinely useful to a guardian, and what could feel judgmental or misleading?
6. What privacy expectations apply to profiles, progress, speech recognition, and optional cloud sync?

## 2. Evidence and limits

The following public sources support broad design cautions, not specific product claims:

| Source | Relevant information | Product implication |
| --- | --- | --- |
| World Health Organization, [Autism](https://www.who.int/news-room/fact-sheets/detail/autism-spectrum-disorders) (17 Sep 2025) | Describes autism as diverse; abilities and support needs vary and can change over time. It also notes that some people experience atypical reactions to sensations. | Offer choices and adjustable settings. Do not infer an individual's needs from a diagnosis or a single default profile. |
| U.S. Centers for Disease Control and Prevention, [About Autism Spectrum Disorder](https://www.cdc.gov/autism/about/index.html) | Notes variation in how people communicate, interact, and learn. | Test instructions and interaction methods with a range of users; avoid presenting one path as universally suitable. |

These sources do not establish that Pippo Learn improves learning, that its scoring model is educationally valid, or that a given color/theme is comfortable for a particular user. Those questions require product-specific research.

## 3. Current product hypotheses

Each statement below is a hypothesis to test, not a finding.

| Hypothesis | What would support it | What would challenge it |
| --- | --- | --- |
| A short, visible sequence helps learners understand what comes next. | Learners or caregivers can explain the next step and move between stages without repeated prompting. | The stages feel restrictive, confusing, or too long. |
| An offline demo lowers setup friction. | A first-time user can reach an activity without creating an account or obtaining credentials. | The demo is hard to find, or setup still asks for unnecessary information. |
| Sensory settings should be changeable and reversible. | Users find the controls, understand their effects, and can restore a comfortable choice. | The settings are hard to locate or the labels do not describe the experience. |
| Effort-oriented tracing feedback is preferable to harsh error messages. | Learners remain willing to repeat or stop by choice and can interpret the feedback. | Stars feel evaluative, unclear, or discouraging. |
| A guardian summary is useful when it is descriptive rather than prescriptive. | Guardians can identify what was practiced without interpreting the chart as a diagnosis. | Charts are confusing or imply unsupported developmental conclusions. |

## 4. Proposed research plan

### Phase A: Expert and adult review

Invite autistic adults, caregivers, special-education educators, and accessibility practitioners to review the flows and language. Ask what is confusing, overstimulating, inaccessible, or missing. Participation should be voluntary, accessible, and compensated where possible.

### Phase B: Formative usability sessions

After revising from Phase A, conduct small, moderated sessions focused on a few tasks:

- Start the offline demo and create a profile using fictional data.
- Change reduced-motion, contrast, voice, or tracing settings.
- Start a lesson, find the next step, and pause or leave.
- Find a practice summary as a guardian.

Begin with adult stakeholders. Include children only when the study has an appropriate review process, guardian consent, child assent, an accessible protocol, and a clear plan to stop immediately if the child is uncomfortable. Never make participation or task completion a condition of access to services or support.

Small formative samples can identify usability issues; they cannot establish population-wide preferences or learning efficacy.

### Phase C: Limited pilot, only if justified

If formative findings support further evaluation, define a separate protocol with relevant educational, privacy, and ethics review. Decide in advance what data is necessary, how long it is retained, who can access it, and how a participant can withdraw. Do not collect raw voice recordings, identifiable child profiles, or detailed health information unless there is a reviewed and essential reason.

## 5. Suggested session approach

1. Explain the purpose in plain language and obtain informed adult consent; obtain age-appropriate child assent for any child participant.
2. Let participants choose whether to use sound, animation, or a device's accessibility features.
3. Use fictional profile information and a test build with no production Firebase project.
4. Give neutral tasks; do not coach unless the participant asks or becomes stuck.
5. Record task outcomes and participant-described barriers, not diagnostic judgments.
6. Offer breaks and an easy stop/withdraw path.
7. Review notes for identifiers, minimize retention, and report only appropriately de-identified themes.

### Measures to consider

- Whether each participant completes the task, asks for help, or chooses to stop.
- Where navigation errors or repeated taps occur.
- Whether users can describe what settings change.
- Self-reported comfort and clarity using a scale the participant can understand, with a non-verbal response option.
- Guardian understanding of progress labels and limits.

Use observations to improve the interface, not to rank children or infer ability from time, stars, speech, or tracing score.

## 6. Recruitment and inclusion considerations

- Do not treat autistic people as a homogeneous group; include different communication, sensory, motor, and support preferences.
- Offer accessible session formats, breaks, plain-language materials, and alternative ways to respond.
- Ask participants what language they prefer for identity and support needs.
- Avoid recruiting only families already comfortable with mobile apps or research.
- Include autistic adult perspectives in decisions about child-facing design.
- Do not claim representativeness from a small convenience sample.

## 7. Data handling checklist

Before research begins:

- Define the minimum data required and a deletion date.
- Keep names, contact details, and research notes separate.
- Do not use production accounts, live child profiles, or production Firebase data.
- Do not capture audio, video, or screenshots containing identifiable information without separate, specific consent.
- Restrict access to the research team and document how withdrawal requests are handled.
- Review applicable local child-data and research requirements with qualified support.

## 8. How findings should change the product

After each research phase, publish a concise, de-identified summary with:

- who was invited and who participated, described only at a safe level of detail;
- the tasks and methods used;
- limitations and possible recruitment bias;
- observations separated from interpretation;
- product changes linked to specific evidence;
- unresolved questions and the next validation step.

If no participants were involved, label the work desk research or design review rather than user research findings.

## References

1. World Health Organization. [Autism](https://www.who.int/news-room/fact-sheets/detail/autism-spectrum-disorders). Fact sheet, 17 September 2025.
2. U.S. Centers for Disease Control and Prevention. [About Autism Spectrum Disorder](https://www.cdc.gov/autism/about/index.html).
