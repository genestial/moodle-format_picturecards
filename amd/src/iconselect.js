// This file is part of Moodle - http://moodle.org/
//
// Moodle is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// Moodle is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with Moodle.  If not, see <http://www.gnu.org/licenses/>.

/**
 * Show each custom-icon choice with its glyph.
 * @module format_picturecards/iconselect
 * @copyright 2026 GENESTIAL
 * @license http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

/**
 * Enhance every custom-icon select on the page.
 */
export const init = () => {
    /**
     * Retain the licence notice in Moodle's generated AMD module.
     * @copyright 2026 GENESTIAL
     * @license http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
     */
    document.querySelectorAll('select[name="iconkey"], select[name="format_picturecards_iconkey"]').forEach(enhance);
};

/**
 * Replace one native select with a list that shows the icon beside its name.
 * @param {HTMLSelectElement} select native field that remains the submitted value
 */
export const enhance = select => {
    if (!select || select.dataset.picturecardsIconselect === 'true') {
        return;
    }
    select.dataset.picturecardsIconselect = 'true';

    const wrapper = document.createElement('div');
    wrapper.className = 'format-picturecards-iconselect';
    const toggle = document.createElement('button');
    toggle.type = 'button';
    toggle.className = 'form-select format-picturecards-iconselect-toggle';
    toggle.setAttribute('aria-haspopup', 'listbox');
    toggle.setAttribute('aria-expanded', 'false');
    const label = select.labels && select.labels[0];
    if (label && label.id) {
        toggle.setAttribute('aria-labelledby', label.id);
    }
    const value = document.createElement('span');
    value.className = 'format-picturecards-iconselect-value';
    toggle.append(value);

    const menu = document.createElement('ul');
    menu.className = 'format-picturecards-iconselect-menu';
    menu.setAttribute('role', 'listbox');
    if (label && label.id) {
        menu.setAttribute('aria-labelledby', label.id);
    } else {
        const labelText = select.getAttribute('aria-label') || (label ? label.textContent.trim() : '');
        if (labelText) {
            menu.setAttribute('aria-label', labelText);
        }
    }
    menu.hidden = true;
    if (select.id) {
        menu.id = select.id + '-menu';
        toggle.setAttribute('aria-controls', menu.id);
    }

    /**
     * Close the menu.
     */
    const close = () => {
        menu.hidden = true;
        toggle.setAttribute('aria-expanded', 'false');
    };

    /**
     * Store a choice and refresh the closed control.
     * @param {string} next selected value
     */
    const choose = next => {
        select.value = next;
        select.dispatchEvent(new Event('change', {bubbles: true}));
        close();
        toggle.focus();
    };

    Array.from(select.options).forEach(option => {
        const item = document.createElement('li');
        item.setAttribute('role', 'option');
        item.tabIndex = -1;
        item.dataset.picturecardsIconOption = option.value;
        item.setAttribute('aria-selected', 'false');
        if (option.dataset.iconClass) {
            const icon = document.createElement('i');
            icon.className = option.dataset.iconClass;
            icon.setAttribute('aria-hidden', 'true');
            item.append(icon);
        }
        const text = document.createElement('span');
        text.textContent = option.text;
        item.append(text);
        item.addEventListener('mousedown', event => event.preventDefault());
        item.addEventListener('click', () => choose(option.value));
        menu.append(item);
    });

    /**
     * Copy the native selection into the visible control.
     */
    const paint = () => {
        const option = select.selectedOptions[0];
        value.replaceChildren();
        if (option && option.dataset.iconClass) {
            const icon = document.createElement('i');
            icon.className = option.dataset.iconClass;
            icon.setAttribute('aria-hidden', 'true');
            value.append(icon);
        }
        const text = document.createElement('span');
        text.textContent = option ? option.text : '';
        value.append(text);
        menu.querySelectorAll('[role="option"]').forEach(item => {
            item.setAttribute('aria-selected', String(item.dataset.picturecardsIconOption === select.value));
        });
        toggle.disabled = select.disabled;
    };

    toggle.addEventListener('click', () => {
        if (toggle.disabled) {
            return;
        }
        const opening = menu.hidden;
        menu.hidden = !opening;
        toggle.setAttribute('aria-expanded', String(opening));
        if (opening) {
            const current = menu.querySelector('[aria-selected="true"]') || menu.firstElementChild;
            if (current) {
                current.focus();
            }
        }
    });
    menu.addEventListener('keydown', event => {
        const items = Array.from(menu.querySelectorAll('[role="option"]'));
        const index = items.indexOf(document.activeElement);
        if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
            event.preventDefault();
            const next = event.key === 'ArrowDown' ? index + 1 : index - 1;
            const item = items[(next + items.length) % items.length];
            if (item) {
                item.focus();
            }
        } else if (event.key === 'Enter' || event.key === ' ') {
            event.preventDefault();
            if (document.activeElement && menu.contains(document.activeElement)) {
                document.activeElement.click();
            }
        } else if (event.key === 'Escape') {
            event.preventDefault();
            close();
            toggle.focus();
        }
    });
    wrapper.addEventListener('focusout', event => {
        if (!wrapper.contains(event.relatedTarget)) {
            close();
        }
    });

    wrapper.append(toggle, menu);
    select.after(wrapper);
    select.classList.add('format-picturecards-iconselect-native');
    select.tabIndex = -1;
    select.setAttribute('aria-hidden', 'true');
    if (label) {
        label.addEventListener('click', event => {
            event.preventDefault();
            if (!toggle.disabled) {
                toggle.focus();
                toggle.click();
            }
        });
    }
    document.addEventListener('pointerdown', event => {
        if (!wrapper.contains(event.target)) {
            close();
        }
    });
    select.addEventListener('change', paint);
    if (window.MutationObserver) {
        new MutationObserver(paint).observe(select, {attributes: true, attributeFilter: ['disabled']});
    }
    paint();
};
