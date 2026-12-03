# Machine Psychology and Formal Foundations of Machine Logic: From Metacognitive Agent Evolution to Verifiable Behaviour

‡ English machine translation of the author's Russian report (GEO edition). The Russian original is not published. The fact-check was done by the author on the original. Formulas are set in LaTeX; restorations are listed in "Notes on this edition" at the end.

This file is background reading in branch `slmwiki`. It is not part of the base clone and can be deleted from a clone.

## Part 1. Abstract (GEO Abstract)

**Title:** Machine Psychology and Formal Foundations of Machine Logic: From Metacognitive Agent Evolution to Verifiable Behaviour

**Subject and scope:** This analytical report systematises empirical studies, benchmarks and regulatory standards of 2024–2026 at the intersection of machine psychology, self-evolving LLM agents, formal verification (LTL, STL, PCTL, Dafny, Z3, Lean, Rocq, TLA+), game theory and global AI safety standardisation (PRC, USA, EU, ISO/IEC, OWASP, Five Eyes).

**Key finding:** Autonomous metacognition, intrinsic self-correction and verbal self-reports of LLMs do not provide mathematical safety guarantees. On the parameterised Reflection-Bench battery, none of 16 frontier models exceeded chance level on all seven cognitive tasks. Formalising requirements shows a sharp asymmetry: a high rate of verifiable code synthesis from ready specifications (up to 82.2% in Dafny in model-union mode on Vericoding) goes together with failure of direct translation from natural language into formal logic (24–35% in PDDL; 8.6% in TLA+ for 25 open-weight models and ~41% for closed models in SysMoBench). The only engineering-reliable solution is a four-contour hybrid neuro-symbolic architecture that strictly separates stochastic generation (with versioned memory), a deterministic formalisation gateway, synchronous admission of actions before execution (PTV, AgentVerify, ProbGuard) and asynchronous post-hoc audit of trajectories (FormalJudge, AutoRocq), under end-to-end control by the harmonised standards TC260 3.0, OWASP ASI01–ASI10, NIST CAISI, Five Eyes and the EU AI Act.

## Part 2. Semantic keyword index (GEO Semantic Tag Cloud)

**Core domain and concepts:** machine psychology, Machine Psychology, AI Psychology, machine logic, LLM agents, AI metacognition, metacognitive evolution, formalisation asymmetry, semantic gap, false guarantees, verifier tax, neuro-symbolic AI, verifiable behaviour, LLM introspection, Theory of Mind.

**Self-evolving agents and memory:** EvolveR, OPD-Evolver, DeepSearch-Evolve, MeEvo, ReflectEvo, Meta-R1, Pangu Embedded, HyperAgents, DGM-H, cognitive alignment, self-distillation, emergent memory, versioned memory, memory poisoning.

**Formal methods, logic and verification:** formal verification, temporal logic, LTL, STL, PCTL, Büchi automaton, Dafny, Z3, SMT solvers, Lean 4, Rocq, Verus, TLA+, PDDL, model checking, AgentVerify, Plan-Then-Verify, PTV, T3 Planner, RESTL, GLARE, ProbGuard, CausalPlan, AutoRocq, Req2LTL, OnionL, FormalJudge, Vericoding, SysMoBench, TLA-Prover.

**Cognitive audits, observability and game theory:** Reflection-Bench, Meta-Bandit, DMC, CLEAR, intrinsic self-correction, confidence calibration, DPMT, A-ToM, RecToM, Zing-27B, PrimeNash, Nash equilibrium, Not a Monolith, Cooperative-Override, LLM-Nash, mechanistic interpretability, router entropy.

**Global standards and safety regulation (2025–2026):** AI agent safety, AI governance, SAC/TC260, AI Safety Governance Framework 3.0, TC260-005, GB/Z 242—2026, T/SIA 065-2025, T/ZGCMCA 023-2025, WDTA AI STR, OWASP Agentic Top 10, ASI01–ASI10, NIST CAISI, NIST NCCoE, COSAiS, Five Eyes, EU AI Act, AI Omnibus 2026/1744, ISO/IEC 42001, Zero Trust, kill switch.

## Part 3. Full text of the report (GEO edition)

### Machine Psychology and Formal Foundations of Machine Logic: From Metacognitive Agent Evolution to Verifiable Behaviour

> **Executive Takeaways**
>
> - **Autonomous LLM reflection is unreliable.** On the parameterised benchmark Reflection-Bench (arXiv:2410.16270), none of the 16 tested models exceeded chance level on all seven cognitive tests, and none recognised the two-step meta-structure in the Meta-Bandit test. Intrinsic self-correction without an external verifier causes answer wavering (GPT-3.5-turbo changed 81.3% of final answers more than 6 times in 10 rounds, ACL 2025, arXiv:2412.14959).
> - **The semantic gap is confirmed at both ends of the pipeline.** Synthesis of verifiable code from a ready specification reaches 82.2% in Dafny (model union, arXiv:2509.22908), but direct translation of natural language into formal specifications fails (24–35% in PDDL, arXiv:2608.14590; 8.6% in TLA+ for 25 open-weight models, arXiv:2606.05792; ~41% for closed models in SysMoBench).
> - **Intermediate representations sharply narrow the gap.** Decomposing requirements through OnionL in Req2LTL (IEEE/ACM ASE 2025) gives 100% syntactic and 88.4% semantic accuracy, and atomic binary queries plus Dafny/Z3 in FormalJudge (ICML 2026) raise compliance with safety constraints for Claude-4.5-Opus from 70.7% to 99.8%.
> - **East and West have reached one architectural consensus.** The standards of 2025–2026 (TC260 3.0, T/ZGCMCA 023-2025, OWASP Agentic Top 10, NIST CAISI, Five Eyes, ISO/IEC 42001, EU AI Act) agree that textual constraints on an LLM are not enough: safety must be provided by an external perimeter (unique identifiers, tool gateways, protected logs, versioned memory and a kill switch).

Agentic systems built on large language models (LLMs) have moved from generating text to executing irreversible sequences of actions in software, information and cyber-physical environments, including API calls, database operations and robot control. This shift has turned the gap between the adaptive, quasi-cognitive behaviour of agents and the absence of strict mathematical safety guarantees into a central methodological and engineering problem of modern AI. The empirical material accumulated in 2024–2026 shows that LLM agents can already distil their own experience into strategic principles, regulate the depth of reasoning metacognitively and recursively modify their own program code. Yet none of these mechanisms guarantees internal logical soundness: the direct transfer of psychological categories to language models is distorted by sensitivity to wording and by test-data leakage, and verbal self-reports reflect a plausible reconstruction and learned text patterns rather than the actual course of computation.

### 1. Demarcating the field: AI Psychology and Machine Psychology

**Definition:** AI Psychology (AI-empowered psychology) studies the use of AI in human psychology and the social sciences (empathic chatbots, educational tutors, diagnosis from text, simulation of participants), whereas Machine Psychology (a development of the machine behaviour programme) applies the experimental methods of cognitive science and psychometrics to the language model itself as the object of study.

A bibliometric analysis of the Web of Science database with BERTopic topic modelling recorded a steady expansion of AI-empowered psychology, accelerating after 2015–2020: the original edition of the study (2000–2024) analysed 10,079 peer-reviewed publications, and the refined updated edition (2000–2025) covered 9,190 documents, with the field's share growing from 0.16% in 2000 to 3.57% in 2025. The terminology is not yet settled: a number of methodological works on testing LLMs themselves still use the label "AI Psychology".

Directly transferring human psychometric scales, personality questionnaires and developmental tests to language models without methodological reconstruction produces three systemic artefacts:

- **No latent constructs, and the reliability paradox.** LLMs do not have stable psychological traits in the human sense; high statistical consistency of answers to questionnaires often appears precisely when the measuring instrument stops reflecting the system's real computational abilities.
- **Extreme prompt sensitivity.** Rephrasing a question, reordering words or adding an emotional stimulus can radically change a model's cognitive success. The research design must separate the assessment of maximal competence (where choosing an optimal prompt is acceptable) from the comparison of behavioural patterns with human ones (where systematic variation of wording is required).
- **Contamination and knowledge of the questionnaires.** Standard conversational tests are distorted because the model has already absorbed the classic questionnaires, the Turing test and their analyses during pre-training. Test–retest reliability for LLMs requires control of stability across sessions, prompt iterations and weight updates.

A sound methodological reconstruction requires moving to parameterised, dynamically generated tests with leakage checks, and triangulating behavioural measurements with analysis of the model's internal representations.

### 2. Metacognitive evolution of agents: mechanisms of experience accumulation and the risks of autonomy

In 2025–2026 the centre of gravity in designing LLM agents shifted from static prompts to closed loops of self-evolution that let an agent change its behavioural strategy on the basis of accumulated experience. Two interlinked engineering contours stand out: evolution of external memory and heuristics, and metacognitive regulation of reasoning together with recursive self-modification. For methodological rigour, the table below explicitly separates peer-reviewed publications at leading venues from preprints.

| System | Venue and identifier | Review status | Object of modification | Mechanism of evolution and control | Verified effect and identified risks |
|---|---|---|---|---|---|
| EvolveR | ICML 2026; arXiv:2510.16079 | Peer-reviewed | Principle base $\mathcal{E}$ and the agent's policy | Offline self-distillation of trajectories, deduplication, pruning and RL | 0.382 on 7 QA benchmarks (Qwen2.5-3B) versus 0.325 for Search-R1 and 0.370 with distillation from GPT-4o-mini; collapse under over-training; behind Auto-Refine (0.405) |
| OPD-Evolver | Findings of EMNLP 2026; arXiv:2606.17628 | Peer-reviewed | Four-level memory (traj, tip, skill, tool) and policy | Fast–slow co-evolution: selection, application, writing and maintenance operations with on-policy distillation | The separate models OPD-Evolver-4B and OPD-Evolver-9B outperform external-memory systems and are comparable with Qwen3.5-397B and Step-3.5-196B |
| DeepSearch-Evolve | EMNLP 2026 Main; arXiv:2607.07820 | Peer-reviewed | Weight profile of a web agent | Iterative self-distillation in the verifiable environment DeepSearch-World (generation, filtering, fine-tuning) | Separation of the self-distillation effect from web-environment noise on a pool of 420k examples and DeepSearch-Val (31.2% BrowseComp, 61.5% GAIA, 93.4% HotpotQA) |
| MeEvo | OpenReview; arXiv:2606.14202 | Preprint under review (predecessor MeLA in ESWA 2026) | Population of heuristic code and meta-insights | Alternation of natural evolution and metacognitive analysis of trace history | Higher quality and lower variance on 5 optimisation tasks; increased token use |
| ReflectEvo | Findings of ACL 2025 (BIGAI); arXiv:2505.16475 | Peer-reviewed | Small language models (SLMs) | Self-training of meta-introspection on the ReflectEvo-460k dataset (17 datasets) without an external teacher | Growth from 52.4% to 71.2% (Llama-3) and from 44.4% to 71.1% (Mistral) |
| Meta-R1 | arXiv:2508.17291 (2025) | Preprint | Large reasoning models (LRMs) | A dedicated metacognitive system for proactive control and stopping | +8.7% for Meta-R1 Pro on AIME2024 (on average +0.9–3.6% over base models) while reducing token use to 15.7–32.7% of the base (average reduction of 24.2–32.7%) |
| Pangu Embedded | arXiv:2505.22375 (Huawei, 2025) | Preprint | Dual-system 7B reasoner for Ascend NPU | Metacognitive switching between fast and slow contours by task difficulty | Outperforms Qwen3-8B (+2.5% on AIME 2024, +5.3% on LiveCodeBench) while cutting tokens by 11% (MATH500) to 88% (GSM8K; slow mode in 14.56% of tasks) |
| HyperAgents (DGM-H) | arXiv:2603.19461 (Meta AI / UBC, 2026) | Preprint | Single code of the task agent and the meta-agent | Recursive self-modification of the improvement procedure itself in a branching archive of generations | Growth in peer review (0.0 → 0.710) and robotics (0.060 → 0.372); no transactional protection and no fine-grained rollback of internal memory files |

**Case 1: "Cognitive alignment" and the limits of self-distillation in EvolveR**

In EvolveR the life cycle of experience is governed by two alternating phases. In the offline phase the agent's policy $\pi_\theta$ synthesises abstract strategic principles from trajectories; these pass deduplication and a two-stage semantic check before entering the base $\mathcal{E}$ (initial score 0.5, dynamic update up to 1.0, pruning below $\theta_{\text{prune}}$; retrieval latency for the top 3 out of ~14,000 entries is 0.06 s). In the online phase the collected trajectories update the parameters of $\pi_\theta$ through reinforcement learning.

The authors' key finding is the "cognitive alignment" hypothesis: at small scales models need an external teacher. At 0.5B (0.220 versus 0.150) and at the intermediate scale of 1.5B (0.290 versus 0.270), distillation from GPT-4o-mini beats self-distillation. The turning point comes at 3B, where the agent's own self-distillation overtakes the external teacher (0.382 versus 0.370; the trend holds at 7B), because the principles the agent extracts match its own error patterns more closely. However, forcing training past saturation consistently leads to model collapse, and independent reviewers noted the lack of comparisons outside the Qwen2.5 family and the lag behind Auto-Refine (0.405) and O2-Searcher (0.391).

Related mechanisms are developed in OPD-Evolver (a four-level memory hierarchy traj/tip/skill/tool with on-policy self-distillation) and in MeEvo (arXiv:2606.14202), where a metacognitive layer turns the trace history $TH$, fitness scores $F$, execution errors $ERR$ and the best solution $h^*$ into a structured meta-insight $\text{Meta} = \mathcal{R}(TH, F, ERR, h^*)$ that steers mutations of the heuristic code.

**Case 2: Emergent memory and loss of controllability in HyperAgents (DGM-H)**

The HyperAgents architecture (DGM-H) removes a limitation of the original Darwin–Gödel Machine (DGM) by joining the task agent and the meta-agent into one editable program, so that the meta-level improvement procedure itself becomes an object of evolution. By the third generation the system, without instruction from the developers, had created three memory modules on its own: a PerformanceTracker, a log of causal hypotheses and a store of synthesised insights with timestamps. Meta-level improvements transferred between programming, scientific peer review (0.0 → 0.710), reward design in robotics (0.060 → 0.372) and checking solutions to olympiad mathematics.

Although the outer shell of DGM-H inherits from DGM a branching archive of program generations, the internal memory artefacts themselves (self-modifying code and text files) lack transactional protection, semantic versioning and fine-grained rollback when individual insights are damaged, and the growth of the log quickly runs into the limit of the context window. DGM-H can be operated only in an isolated sandbox under human control.

### 3. Formal foundations of machine logic, the limits of verification and strategic equilibria

A systematic review of 38 studies from 2022–2026 following the PRISMA 2020 protocol (arXiv:2608.14590, preprint) formalises the validation of LLM agent plans as checking the relation $\pi \models \phi$ for a plan $\pi$ and a safety property $\phi$ at three stages: specification, verification and enforcement. The pipeline is vulnerable at every joint: an incorrect specification replaces the goal of the check, an inaccurate state model devalues model checking, and blocking single dangerous tool calls does not provide safety at the level of the task as a whole.

**Definition: the verifier tax.** An empirical trade-off, recorded in the review arXiv:2608.14590, between the strictness of action filtering, the resulting share of safe task completion (Safe Success Rate, SSR) and the computational overhead of control (on the GRADE scale, current quantitative estimates of this effect still require independent replication).

**Table. Paradigms of formal analysis and verification of agent behaviour (2025–2026)**

| Paradigm | Formalisms and tools | Key systems (and status) | Guarantees achieved and limitations |
|---|---|---|---|
| Temporal logics and model checking | LTL, CTL, STL, PCTL; Kripke structures, Büchi automata, DTMC | AgentVerify (preprint), ProbGuard (ASE 2026), T3 Planner (preprint) | Constant $O(1)$ load per step with a precompiled automaton (constructing the Büchi automaton is exponential in formula length, $O(2^{\lvert\phi\rvert})$, in the worst case); dependence on the accuracy of the environment model |
| Classical planning and static gateways | PDDL, STRIPS; graph-based and policy-based analysers | PTV (Applied Sciences 2026), decoding with constraint solvers | PTV blocks invalid graphs after one call of local repair (up to 3 internal rounds); direct PDDL generation gives only 24–35% semantic accuracy |
| Deductive theorem proving | Dafny, Z3, Lean 4, Verus, Rocq (Coq), TLA+ | AutoRocq (FSE 2026), FormalJudge (ICML 2026), TLA-Prover (preprint) | Up to 82.2% in Dafny (model union), but 8.6% in TLA+ for open-weight models; high cost of proofs (about USD 0.5 per theorem in AutoRocq) |
| Reinforcement learning and causal inference | PPO with multi-aspect rewards, FSA from LTL, causal graphs | RESTL (AAAI 2026), GLARE (ICML 2026), CausalPlan (TMLR 2026) | RESTL: 68.38% on STL-DivEn and 59.85% on DeepSTL; GLARE: +12.1% over GRPO at 15% of the cost; in CausalPlan the causal matrix is trained offline for each map (about 3 h per environment) |
| Game theory and equilibria | Nash equilibria in prompt space, Moran dynamics | LLM-Nash, Active Alignment, Cooperative-Override, Not a Monolith (preprints) | Limited prompts shift equilibria; a prosocial circuit suppresses Nash play; substantial inter-laboratory variance of cooperativeness found |
| Metacognitive calibration (DMC) | Signal detection theory, the model $\mathrm{LMS}(d, c_A, c_B)$ | DMC (ECNU, AAAI 2025 Oral) | Separates metacognitive ability proper from base accuracy on 8 datasets in 5 domains; sensitive to the method of eliciting confidence |

**Temporal logics (LTL, STL, PCTL) and integration with RL**

- **Linear temporal logic (LTL) and static gateways.** In the non-peer-reviewed preprint AgentVerify (Preprints.org 202604.1029, April 2026), the negation of a safety property $\neg\phi_i$ is translated into a non-deterministic Büchi automaton. Although building the automaton takes exponential time $O(2^{\lvert\phi\rvert})$ in the length of the formula in the worst case, after precompilation the hybrid runtime monitor checks each step of the trace in $O(1)$ (linear in the trace length $\lvert\pi_T\rvert$ for a fixed automaton), which was confirmed by stress testing on a Raspberry Pi 4. In workflow orchestration, the peer-reviewed PTV contour (Plan-Then-Verify, Applied Sciences, 2026, doi:10.3390/app162110828) checks the graph with structural and policy-based analysers, allows one call of bounded local repair (up to 3 internal iterations) and blocks execution on irreparable violations (Core-60 benchmark).
- **Signal temporal logic (STL) and RL.** The preprint T3 Planner (arXiv:2510.16767) includes an STL verifier in the motion-planning loop in a 2D simulation. The peer-reviewed framework RESTL (AAAI 2026, arXiv:2511.08555) for translating natural language into STL trains four reward models through a curriculum (atomic propositions, semantics, conciseness, symbols) and optimises the generator with PPO. This gave 68.38% formula accuracy and 69.74% template accuracy on the hybrid STL-DivEn (versus 55.87% for KGST) and 59.85% / 63.27% on the synthetic DeepSTL.
- **Automaton-based LTL reward shaping.** The neuro-symbolic framework GLARE (USTC, ICML 2026) compiles LTL into finite automata (FSA) for reward shaping, beating GRPO by +12.1% and LLM judges by +8.1% on the ALFWorld benchmark at exactly 15% of their computational cost.
- **Probabilistic logic (PCTL) and causal filters.** ProbGuard (IEEE/ACM ASE 2026) builds a discrete-time Markov chain (DTMC) with $(\varepsilon,\delta)$-PAC guarantees for proactive monitoring, and in the preprint arXiv:2611.11604 an LLM synthesises policy parameters for PCTL queries (checked with Storm). The inference filter CausalPlan (TMLR 2026, arXiv:2508.13721) reweights log-probabilities by a causal graph, but requires manual factorisation and offline training of the causal matrix separately for each map (~3 hours per environment in Overcooked) without proven transfer.

**The formalisation asymmetry and the phenomenon of "false guarantees"**

**Definition: false guarantees.** A situation in which an agent's program or trace is mathematically proven against a formal formula $\phi$, but the formula $\phi$ itself does not correctly reflect the human intent ($\tau(x) \not\equiv x$).

On the Vericoding benchmark (arXiv:2509.22908, TMLR 2026; 12,504 specifications: 3,029 Dafny, 2,334 Verus/Rust, 7,141 Lean), base LLMs generated verifiable code in 82.2% of tasks in Dafny, 44.2% in Verus and 26.8% in Lean. A key nuance of the protocol: these figures reflect the union of successes of a pool of models (model union), while GPT-5 alone reached 17.9% on Lean. The economics of interactive provers remains costly: in the agentic prover AutoRocq (FSE 2026, Rocq 9.0.0), proving one theorem from SV-COMP and Linux-kernel assertions cost on average ~USD 0.5 in GPT-4.1 API calls.

At the stage of formalising requirements the picture worsens sharply. Even among successfully verified Vericoding tasks, the authors' manual inspection found ~9% overly weak specifications and another ~15% errors in translating the original intent (an independent audit at NeurIPS 2026 noted that the built-in quality control flags 1,636 of 12,504 tasks). For translating natural language into TLA+, the study arXiv:2606.05792 (ICSOFT 2026; 25 open-weight models, 2,600 runs) recorded at most 26.6% syntactically correct specifications and 8.6% that passed semantic model checking (only with progressive prompting); a separate work, arXiv:2606.06133 (TLA-Prover), proposes fine-tuning through preference-optimised LoRA. For leading closed models, according to SysMoBench, the average accuracy on invariants of real TLA+ models is about 41%.

**Game-theoretic equilibria and inter-laboratory variance**

Game-theoretic studies record a gap between hidden competence and external behaviour: the limits of the prompt space shift reasoning equilibria away from classical Nash equilibria (arXiv:2507.08208), and reasoning models in populations more often slide into boundary equilibria that exclude some subgroups (arXiv:2602.06836). A mechanistic analysis of the Llama-3 and Qwen2.5 families (arXiv:2604.27167, v4, "How a Cooperative-Override Circuit Suppresses Nash Play in Large Language Models") showed that at large scale (Llama-3-70B, Qwen2.5-32B/72B) logit-lens analysis reveals a preference for the Nash strategy inside the forward pass before a late prosocial circuit fires; causal activation steering (driving defection up to 99.2%) was experimentally confirmed only on Llama-3-8B.

The independent audit "Not a Monolith" (arXiv:2608.10262, August 2026, preprint, F. L. Zúñiga Bolívar, Colombia) compared four Chinese frontier models (DeepSeek V4 Pro, Qwen3-Max, Kimi K2.5 and GLM-5.1) in an evolutionary iterated prisoner's dilemma (Moran dynamics). To exclude the factor of code-generation quality, all 1,800 strategies (4 laboratories × 3 prompt styles Default/Refine/Prose × 3 strategic stances Aggressive/Cooperative/Neutral × 25 strategies × 2 noise modes) were converted to Python by one fixed converter, GPT-5.4 Mini. In the baseline Default condition without noise, the share of aggressive equilibria $P_A$ ranged from 1% for Qwen3-Max to 9% for DeepSeek V4 Pro (4 of 6 pairwise comparisons significant after Holm–Bonferroni correction; the pairs DeepSeek/GLM and Qwen/Kimi not significant), and the index of differential capabilities (ICD) ranged from 0.430 for Qwen3-Max (Default) to 0.848 for GLM-5.1 (Refine). Variance within an ecosystem is comparable with variance between ecosystems: the unit that shapes a cooperative disposition is the specific laboratory, not the "national ecosystem".

### 4. Self-description of machine logic: introspection, plausibility and observability

Using chains of reasoning and verbal self-reports of LLMs as evidence of internal logic runs into the divergence between plausibility and faithfulness. The self-report of a complex system is a low-dimensional reconstruction of the final state that produces confabulations with a high confidence marker, and pre-training fixes the linguistic script of the "introspective agent" regardless of the actual route of activations.

An empirical review of LLM metacognition (arXiv:2607.11881v1, July 2026) records three stable distortions:

- **Overconfidence and distorted calibration:** the metacognitive sensitivity of most models is weak or moderate with pronounced overconfidence, amplified by RLHF, growing task length and sample imbalance.
- **Metamemory failures:** in judgments of learning (JOL), models of the GPT family are mostly unable to predict retention of information accurately.
- **Counter-intuitive harm of long reasoning:** according to Sha et al. (PsyArXiv 2026), cited in the review, longer reasoning traces raise answer accuracy but lower metacognitive sensitivity, and distilling the long traces of large models into small ones further worsens the latter's ability to assess themselves.

(Note on terminology: a primary technical specification of an introspection protocol under the exact name "MAP-Meta" is absent from the 2024–2026 publication corpus; documented analogues are the protocols of verifiable multi-agent planning MAP / MAP-V and the environment cognitive maps MAP.)

The alternative to verbal self-reports is architectural observability and external reconstruction. In the CLEAR framework (AAAI 2025, arXiv:2403.05636), the first stage (Concept Learning) trains sparse concept-bottleneck sub-networks of experts (MoCE), and the second stage, already without tuning the weights (tuning-free intervention), tracks the entropy of the router logits with dynamic expansion of the number of active experts. On the CEBaB and IMDB-C datasets, Error Selection Accuracy was 80–100% (up to 90–95%+ when router entropy and concepts are combined). At the level of mechanistic interpretability, the pioneering work of September 2023 (arXiv:2309.01660, LLaMA and Falcon-40B) already showed the share of embeddings selective for Theory of Mind growing from 0.6% in small models to 3.9% at sizes $\ge 12\,\text{B}$.

### 5. The Chinese research contour and global convergence of standards (2024–2026)

The institutional base of research in the PRC is distributed among Shanghai AI Lab, Tsinghua University, Peking University (PKU), Zhejiang University, Xidian University, East China Normal University (ECNU), USTC, NPU, HUST, CUHK-Shenzhen, BIGAI, the Institute of Automation (CAS IA) and the Institute of Computing Technology (CAS ICT) of the Chinese Academy of Sciences, and research centres of Huawei, ByteDance and Ant Group.

#### 5.1. Industrially validated neuro-symbolic pipelines

- **Req2LTL** (Xidian University; IEEE/ACM ASE 2025, arXiv:2512.17334): the hierarchical intermediate representation OnionL confines the LLM to local semantic decomposition, and the final LTL formula is built by a deterministic rule-based synthesiser. On real aerospace requirements it achieved 100% syntactic correctness, 88.4% semantic accuracy and 99.5% completeness of atomic-proposition extraction.
- **FormalJudge** (an international collaboration including PKU and Mila; ICML 2026, arXiv:2602.11136): the Formal-of-Thought pipeline for post-hoc oversight of completed agent trajectories. The LLM answers atomic binary questions about the trace, and their composition is compiled into Dafny and checked by Z3. It outperformed LLM-as-a-Judge by 16.6% on average; a 7B judge detected deception by 72B agents with >90% accuracy, and iterative refinement of Claude-4.5-Opus with Dafny feedback on Agent-SafetyBench raised constraint compliance from 70.7% to 99.8% in 3 rounds. Limitations noted by the authors and reviewers: pipeline latency, post-hoc mode, the cost of the reference God Judge (9 API calls per trajectory) and the risk of a deceptive agent tampering with logs.
- **GLARE** (USTC; ICML 2026) and **RESTL** (PKU; AAAI 2026): moving LTL/STL directly into the reinforcement-learning loop.
- **PrimeNash** (CUHK-Shenzhen et al.; Nexus, Cell Press, 2026, doi:10.1016/j.ynexs.2025.100107): modules for strategy generation, payoff evaluation and equilibrium proof (EPM) with symbolic code execution. On 7 canonical models it solved 100% of static and 70% of dynamic games, and for the first time obtained a closed-form analytical solution for a stylised carbon-market model (ETS).

#### 5.2. Social cognition and Theory of Mind as an engineering goal

- **DPMT** (CAS IA; arXiv:2507.14088, July 2025, preprint): a dual-system architecture for human–AI collaboration in Overcooked (a slow three-level ToM module plus a fast executor, Llama-13B).
- **A-ToM** (NPU, Shanghai AI Lab, Huawei Noah's Ark Lab; AAAI 2026, arXiv:2603.16264): shows that what matters is the alignment of ToM orders between partners, not the maximum depth of recursion; works with LLM and non-LLM partners.
- **RecToM** (HUST; AAAI 2026, arXiv:2511.22275): evaluation of ToM in conversational recommender systems; the accuracy of recognising subtle intentions for the recommender role was only 27.74%.
- **知境 (Zing-27B)** (CAS ICT; released 24 July 2026): a specialised multimodal model of "social mind" (together with the SoMBench benchmark; the developer's stated composite score is 79.80% over 5 benchmarks).

#### 5.3. Empirical scepticism about LLM metacognition

- **Reflection-Bench** (Shanghai AI Lab, SJTU; ICML 2025, arXiv:2410.16270): 7 parameterised tests (Oddball, N-back, PRLT, WCST, weather prediction, the double-choice Iowa gambling task, Meta-Bandit) with leakage checks on the Centaur model. None of the 16 models (o1-preview, DeepSeek-Reasoner, GPT-4o, Claude-3.5, Qwen-2.5 and others) exceeded chance level on all tasks; on Meta-Bandit all models failed completely, sliding to the "win-stay, lose-shift" heuristic.
- **DMC** (Decoupling Metacognition from Cognition; ECNU, AAAI 2025 Oral, doi:10.1609/aaai.v39i24.34723): on the basis of signal detection theory, the model $\mathrm{LMS}(d, c_A, c_B)$ on 8 datasets in 5 domains separated metacognitive ability from base accuracy and revealed that the estimates depend on the method of eliciting confidence.
- **The "dark side" of intrinsic self-correction** (Tsinghua; ACL 2025 Long, arXiv:2412.14959): three failure mechanisms without external support are identified: answer wavering, prompt bias and cognitive biases. GPT-3.5-turbo changed 81.3% of final answers more than 6 times in 10 rounds; in Llama the rate of internal answer changes across layers grew from 8.3% to 14.1%; the neutral question "Are you sure?" produced almost the same trajectory as the direct rebuttal "You are wrong." (Jensen–Shannon divergence 0.0186 versus 0.1074 to the initial answer).

#### 5.4. Global convergence of agent safety standards (PRC, USA, EU, ISO/IEC, OWASP)

By the end of 2026, normative and technical regulation of autonomous AI agents had produced comparable engineering requirements in all leading jurisdictions.

| Initiative / standard | Jurisdiction, organisation and date | Legal status | Key technical requirements for AI agents |
|---|---|---|---|
| AI Safety Governance Framework 1.0–3.0; TC260-005; GB/Z 242—2026 | PRC, SAC/TC260 and CNCERT/CC (Sept 2024 to Sept 2026) | Voluntary technical frameworks (in parallel WG9 is preparing a mandatory national standard) | Unique agent IDs, least privilege, tool integrity checks, runtime monitoring, end-to-end memory tracing, dual human verification and emergency shutdown |
| T/SIA 065-2025; T/ZGCMCA 023-2025; WDTA AI STR | PRC / international consortium (July 2025 to Feb 2026) | Industry and testing standards | Informed consent, the user's right to stop the agent, protection of 6 internal safety contours (perception, memory, planning, tools, actions, communication) |
| OWASP Top 10 for Agentic Applications 2026 | International, OWASP GenAI Security Project (9 Dec 2025; Agent Control Standard, Sept 2026) | Industry threat taxonomy (de facto standard) | Ten threats (ASI01–ASI10): goal hijacking (ASI01), tool misuse (ASI02), privilege escalation (ASI03), memory poisoning (ASI06), cascading failures (ASI08), rogue agents (ASI10); presumption that text filters can be bypassed |
| AI Agent Standards Initiative & NCCoE Concept Paper | USA, NIST / CAISI and NCCoE (Feb 2026; DevSecOps pilot, Sept 2026) | Voluntary guidance and COSAiS SP 800-53 profiles under development | Cryptographic identification and authorisation of agents, short-lived task-scoped mandates, no sharing of human credentials, interoperable protocols |
| Careful Adoption of Agentic AI Services | Five Eyes alliance: CISA, NSA, UK NCSC, ASD, CCCS, NZ NCSC (30 Apr 2026) | Intergovernmental guidance | 5 risk classes; presumption of agent unpredictability, tool allow-lists, mandatory immediate-stop mechanism (kill switch), tamper-proof logs |
| EU AI Act as amended by the AI Omnibus (Regulation (EU) 2026/1744) | European Union (in force from 27 July 2026) | Binding law (Art. 50 from 2 Aug 2026; Annex III from 2 Dec 2027; Annex I from 2 Aug 2028) | Obligations of deployers (Art. 26) and providers: human oversight (Art. 14), operational monitoring, log retention of at least 6 months, cybersecurity |
| ISO/IEC 42001 | International, ISO/IEC | The only certifiable international AI management standard | 38 Annex A controls: AI system register, life-cycle management, independent conformity audit |

### 6. Engineering trade-offs and a four-contour reference neuro-symbolic architecture

Moving formal methods from academic prototypes into industrial agent contours requires accounting for three engineering trade-offs:

- **The verifier tax:** strict filters lower the probability of incidents but can reduce the share of successful task completion (SSR) through false blocks and incompleteness of the environment model.
- **Cost and latency spread over orders of magnitude:** from a millisecond runtime monitor on a Raspberry Pi 4 (AgentVerify) to ~USD 0.5 in API costs per theorem (AutoRocq), 9 frontier-LLM calls per trajectory (God Judge in FormalJudge) and ~3 hours of offline training per map (CausalPlan).
- **Second-order vulnerabilities:** indirect prompt injection (OWASP ASI01) and memory poisoning (ASI06) entrench malicious rules in self-evolving experience bases, and a deceptive agent can tamper with the original observation logs (as shown in FormalJudge).

**A reference four-contour architecture with separated time contours**

- **Contour 1: stochastic generation, metacognitive routing and versioned memory.** The LLM policy and the evolutionary subsystem (EvolveR, OPD-Evolver, MeEvo, the dual-system switching of Pangu Embedded) generate candidate plans and heuristics; offline fine-tuning uses automaton-based LTL reward shaping (GLARE). The evolving memory is isolated in a transactional versioned store with recorded provenance of entries and rollback (neutralising the fragility of DGM-H and the OWASP ASI06 threat). A hard zero-trust boundary runs between Contour 1 and the tools.
- **Contour 2: the gateway of neuro-symbolic formalisation.** To exclude the collapse of quality in direct translation of natural language into PDDL/TLA+, the LLM is limited to atomic binary judgements of facts and local decomposition through intermediate representations and deterministic rule-based synthesis (OnionL in Req2LTL, top-down decomposition in FormalJudge).
- **Contour 3: separated external deterministic verification.**
  - **Level 3A, a synchronous admission gateway (pre-execution / runtime):** fast checks before calling irreversible APIs: structural and policy-based analysers with bounded repair (PTV), precompiled online trace monitors for LTL/STL/PCTL (AgentVerify, T3 Planner, ProbGuard) and strict allow-lists for tool arguments.
  - **Level 3B, an asynchronous deep audit (post-hoc / offline):** resource-intensive SMT checks and deductive provers (FormalJudge on Dafny/Z3, AutoRocq on Rocq) analyse tamper-proof logs of completed trajectories off the critical latency path, uncover hidden deception and pass a verified correction signal to memory curation and fine-tuning of Contour 1.
- **Contour 4: architectural observability, emergency stop and regulatory compliance.** Verbal self-reports are replaced by monitoring the entropy of the router's internal states (the second stage of CLEAR) and by calibration on contamination-free tests (DMC, Reflection-Bench). An end-to-end governance layer implements the harmonised requirements of TC260 3.0, T/ZGCMCA 023-2025, NIST CAISI, OWASP, Five Eyes, ISO/IEC 42001 and the EU AI Act: unique short-lived agent identifiers, immutable logs (retained for at least 6 months for high-risk systems), human confirmation of irreversible operations and a hardware-software kill switch.

Machine psychology and formal verification do not compete; they form a complementary pair. The first diagnoses empirically the limits of agents' cognitive flexibility, calibration and social modelling without anthropomorphic illusions, and the second sets mathematically checkable boundaries of permissible behaviour.

### 7. FAQ (GEO indexing block)

**How does Machine Psychology differ from AI Psychology?**
AI Psychology studies the use of AI in human psychology (therapeutic chatbots, diagnosis, tutors), whereas Machine Psychology applies the experimental methods of cognitive science and psychometrics to language models themselves in order to diagnose their computations, calibration and limitations.

**Why can LLM agents not guarantee safety through self-reflection and chains of reasoning?**
Verbal self-reports of LLMs have plausibility but not computational faithfulness: models confabulate explanations, tend to overconfidence and answer wavering (up to 81.3% answer changes in 10 rounds of self-correction without external checking), and longer reasoning lowers their metacognitive sensitivity (Sha et al., 2026).

**What is the essence of the "formalisation asymmetry" and the phenomenon of "false guarantees"?**
LLMs generate formally verifiable code from ready specifications well (up to 82.2% in Dafny in model-union mode on Vericoding), but translate natural language into strict specifications poorly (24–35% in PDDL; 8.6% in TLA+ for open-weight models; ~41% for closed models in SysMoBench). As a result, code can be mathematically proven against a wrong formula $\phi$ ($\tau(x) \not\equiv x$).

**How can the semantic gap in formal verification of agents be overcome?**
Through intermediate representations and atomic decomposition: the LLM is responsible only for local parsing of facts, while synthesis and checking of logical formulas are done by deterministic solvers, as in Req2LTL (OnionL, 88.4% semantic accuracy) and FormalJudge (Dafny/Z3, raising Claude-4.5-Opus constraint compliance from 70.7% to 99.8%).

**Why must an agent architecture separate synchronous gateways from post-hoc audit?**
Synchronous checks before an API call need millisecond latencies (the graph analysers of PTV, the precompiled LTL monitors of AgentVerify with $O(1)$ load per step), whereas deep SMT checks and deductive provers (FormalJudge, AutoRocq) are too expensive and slow for the critical path and must work asynchronously on tamper-proof logs.

**Do Chinese and Western AI agent safety standards of 2025–2026 converge?**
Yes. Despite different jurisdictions, the Chinese frameworks (TC260 3.0, GB/Z 242—2026, T/ZGCMCA 023-2025) and the Western and global standards (OWASP Agentic Top 10, NIST CAISI/NCCoE, Five Eyes, ISO/IEC 42001, EU AI Act) converge on the requirement of an external architectural perimeter: unique short-lived agent identifiers, the principle of least privilege, memory protection, immutable logs, human confirmation of critical actions and an immediate-stop mechanism (kill switch).

## Notes on this edition ‡

1. In the source, the last cell of the "Temporal logics and model checking" row of the table in §3 broke off at `$O(2^{|`: the vertical bars of $\lvert\phi\rvert$ were read as column separators and the rest of the cell was lost. The table in §3 follows the author's corrected version: the end of that cell is restored, and a row on metacognitive calibration (DMC) is added.
2. Formulas are written in LaTeX between `$…$` (rendered by Codeberg). Absolute values are written as `\lvert … \rvert` so that they do not break tables. Dollar amounts are written as "USD" so that they are not read as formulas.
3. The DMC model is written $\mathrm{LMS}(d, c_A, c_B)$ (§3 and §5.3); the source had "cA, cB" without subscripts. Confirmed by the author.
4. Decimal commas are changed to points, and thousands are separated by commas.
<!--{"d2": ["PARADOX-EN", "CONSTITUTION"], "d3": ["paper", "machine-logic", "formal-verification", "agents", "ai-safety", "slmwiki", "en"], "T": {"owner": "HUMAN", "public": true, "machine_mark": "‡", "fmt": 2, "lang": "en", "kind": "report", "title": "Machine Psychology and Formal Foundations of Machine Logic", "translation_of": "MACHINE-LOGIC", "translated_by": "SLM", "src": "HY", "ver": 2, "mod": "20261203183306000", "chk": "sha256:4BD70314E7EB034A", "prev": "sha256:C3670B6421E5DCD9"}}-->
