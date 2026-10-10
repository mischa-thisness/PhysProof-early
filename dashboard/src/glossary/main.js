import { GLOSSARY_POPUPS } from '../lib/glossary-index.js';
import { createGlossaryMatcher, installGlossaryTooltips } from '../lib/glossary-tooltips.js';

installGlossaryTooltips(GLOSSARY_POPUPS, createGlossaryMatcher);
