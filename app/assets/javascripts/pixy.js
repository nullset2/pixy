(function () {
  'use strict';

  function csrfToken() {
    var meta = document.querySelector('meta[name="csrf-token"]');
    return meta ? meta.getAttribute('content') : '';
  }

  function execScript(text) {
    (0, eval)(text);
  }

  function modalFor(trigger) {
    var selector = trigger.getAttribute('data-target') || trigger.getAttribute('href');
    return selector && selector.charAt(0) === '#' ? document.querySelector(selector) : null;
  }

  function closeModal(modal) {
    if (!modal) return;
    modal.style.display = 'none';
    modal.classList.remove('in');
    modal.removeEventListener('click', onModalClick);
    document.body.classList.remove('modal-open');
    if (modal._pixyBackdrop) {
      modal._pixyBackdrop.remove();
      modal._pixyBackdrop = null;
    }
  }

  function onModalClick(event) {
    if (event.target === this || event.target.closest('[data-dismiss="modal"]')) {
      closeModal(this);
    }
  }

  function loadRemote(modal, url) {
    fetch(url, {
      headers: { 'X-Requested-With': 'XMLHttpRequest', 'Accept': 'text/html' },
      credentials: 'same-origin'
    }).then(function (response) {
      return response.text();
    }).then(function (html) {
      var content = modal.querySelector('.modal-content');
      if (content) content.innerHTML = html;
    });
  }

  function openModal(modal, remote) {
    if (!modal) return;
    var backdrop = document.createElement('div');
    backdrop.className = 'modal-backdrop fade in';
    document.body.appendChild(backdrop);
    modal._pixyBackdrop = backdrop;
    modal.style.display = 'block';
    modal.classList.add('in');
    document.body.classList.add('modal-open');
    modal.addEventListener('click', onModalClick);
    if (remote) loadRemote(modal, remote);
  }

  function submitRemoteForm(form, submitter) {
    var method = (submitter && submitter.getAttribute('formmethod')) || form.getAttribute('method') || 'POST';
    var action = (submitter && submitter.getAttribute('formaction')) || form.getAttribute('action');
    var headers = { 'Accept': 'text/javascript', 'X-Requested-With': 'XMLHttpRequest' };
    var token = csrfToken();
    if (token && !/^(GET|HEAD)$/i.test(method)) headers['X-CSRF-Token'] = token;

    var data = new FormData(form);
    if (submitter && submitter.name) data.append(submitter.name, submitter.value);

    fetch(action, {
      method: method,
      body: data,
      headers: headers,
      credentials: 'same-origin'
    }).then(function (response) {
      return response.text();
    }).then(execScript);
  }

  function submitMethodLink(link) {
    var method = link.getAttribute('data-method') || 'post';
    var form = document.createElement('form');
    form.method = 'post';
    form.action = link.href;
    form.style.display = 'none';

    var methodInput = document.createElement('input');
    methodInput.type = 'hidden';
    methodInput.name = '_method';
    methodInput.value = method;
    form.appendChild(methodInput);

    var token = csrfToken();
    if (token) {
      var tokenInput = document.createElement('input');
      tokenInput.type = 'hidden';
      tokenInput.name = 'authenticity_token';
      tokenInput.value = token;
      form.appendChild(tokenInput);
    }

    document.body.appendChild(form);
    form.submit();
  }

  document.addEventListener('click', function (event) {
    var toggle = event.target.closest('[data-toggle="modal"]');
    if (toggle) {
      event.preventDefault();
      openModal(modalFor(toggle), toggle.getAttribute('data-remote'));
      return;
    }

    var methodLink = event.target.closest('a[data-method]');
    if (methodLink) {
      event.preventDefault();
      if (methodLink.hasAttribute('data-confirm') && !window.confirm(methodLink.getAttribute('data-confirm'))) return;
      submitMethodLink(methodLink);
      return;
    }

    var confirmLink = event.target.closest('a[data-confirm]');
    if (confirmLink && !window.confirm(confirmLink.getAttribute('data-confirm'))) {
      event.preventDefault();
      return;
    }

    var navbarToggle = event.target.closest('.navbar-toggle');
    if (navbarToggle) {
      var target = document.querySelector(navbarToggle.getAttribute('data-target'));
      if (target) target.classList.toggle('in');
    }
  });

  document.addEventListener('click', function (event) {
    var button = event.target.closest('form[data-remote] input[type="submit"], form[data-remote] button[type="submit"]');
    if (button) button.form._pixySubmitter = button;
  });

  document.addEventListener('submit', function (event) {
    if (event.target.hasAttribute('data-remote')) {
      event.preventDefault();
      submitRemoteForm(event.target, event.target._pixySubmitter);
      event.target._pixySubmitter = null;
    }
  });

  document.addEventListener('keydown', function (event) {
    if (event.key === 'Escape') closeModal(document.querySelector('.modal.in'));
  });

  document.addEventListener('DOMContentLoaded', function () {
    closeModal(document.querySelector('.modal.in'));
  });

  window.PixyModal = {
    hide: function (id) {
      closeModal(document.getElementById(id));
    },
    setContent: function (id, html) {
      var modal = document.getElementById(id);
      var content = modal && modal.querySelector('.modal-content');
      if (content) content.innerHTML = html;
    }
  };
})();
