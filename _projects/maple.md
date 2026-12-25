---
title: MAPLE
kicker: Project · ANR
permalink: /projects/maple/
description: Mathematical Analysis of Pattern Learning and Extraction — an ANR project led by Bruno Loureiro.

pi:
  - name: Bruno Loureiro
    role: Principal Investigator
    image: /assets/img/projects/maple/loureiro.webp
    url: /

members:
  - name: Arie Wortsman
    role: PhD student
    image: /assets/img/projects/maple/wortsman.webp
    url: https://scholar.google.com/citations?user=O3qupqEAAAAJ&hl=en
  - name: Leonardo Defilippis
    role: Former PhD student (2023–2026)
    image: /assets/img/projects/maple/defilippis.webp
    url: https://scholar.google.com/citations?user=-df-QMIAAAAJ&hl=en
  - name: Pierre Mergny
    role: Postdoc
    image: /assets/img/projects/maple/mergny.webp
---

![MAPLE logo](/assets/img/projects/maple/maple_logo.png){: style="width: 100%; max-width: 560px; margin: 0 0 2rem 0;" }

The [ANR](https://anr.fr/) project *Mathematical Analysis of Pattern Learning and Extraction* (MAPLE) aims to address one of the most pressing questions in modern machine learning: how neural networks learn features from data and how it impacts their generalisation abilities. Despite their widespread success, the mathematical mechanisms that drive feature learning in deep neural networks remain poorly understood. This gap hinders our ability to design more efficient, scalable models, especially in an era where computational resources are becoming increasingly scarce. MAPLE seeks to establish a comprehensive mathematical framework that explains how neural networks adapt to data during training, with a particular focus on representational learning. The project addresses three core questions:

1. How do neural networks adapt to the structure of data?
2. How do architectural choices, such as convolutional networks or transformers, influence the representations learned?
3. How does the emergent capabilities of neural networks arise from feature learning?

## Principal Investigator

{% include people-cards.html people=page.pi %}

## Project members

{% include people-cards.html people=page.members %}

## Project publications

{% comment %} Lists papers with `maple = {true}` in _bibliography/papers.bib {% endcomment %}
<div class="pubs">
{% bibliography --query @*[maple=true] %}
</div>

## Funding

![ANR](/assets/img/projects/maple/anr.jpg){: width="400" style="margin: 0" }
