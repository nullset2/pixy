document.addEventListener('DOMContentLoaded', function () {
  // Fade notice
  setTimeout(function () {
    var notice = document.getElementById('notice');
    if (!notice) return;
    notice.style.transition = 'opacity 0.2s ease';
    notice.style.opacity = '0';
    setTimeout(function () { if (notice.parentNode) notice.style.display = 'none'; }, 200);
  }, 2000);

  // Linkify @id references inside comment content.
  var comments = document.querySelectorAll('.comment-box .thumbnail[id^="comment_"]');
  comments.forEach(function (comment) {
    linkifyReferences(comment);
  });

  // Highlight if page loaded/navigated to a comment hash.
  var m = (window.location.hash || '').match(/^#comment_(\d+)$/);
  if (m) activateCommentRef(m[1], false);
});

function linkifyReferences(container) {
  var walker = document.createTreeWalker(container, NodeFilter.SHOW_TEXT, {
    acceptNode: function (node) {
      if (!node.nodeValue || node.nodeValue.indexOf('@') === -1) return NodeFilter.FILTER_REJECT;
      var parent = node.parentNode;
      if (!parent) return NodeFilter.FILTER_REJECT;
      var tag = parent.nodeName.toLowerCase();
      if (tag === 'a' || tag === 'script' || tag === 'style' || tag === 'textarea') return NodeFilter.FILTER_REJECT;
      return NodeFilter.FILTER_ACCEPT;
    }
  });

  var nodes = [];
  while (walker.nextNode()) nodes.push(walker.currentNode);

  nodes.forEach(function (node) {
    var text = node.nodeValue;
    var re = /@(\d+)/g;
    var match;
    var last = 0;
    var frag = null;

    while ((match = re.exec(text)) !== null) {
      if (!frag) frag = document.createDocumentFragment();
      var before = text.slice(last, match.index);
      if (before) frag.appendChild(document.createTextNode(before));

      var id = match[1];
      var a = document.createElement('a');
      a.href = '#comment_' + id;
      a.className = 'comment-ref-link';
      a.textContent = match[0];
      a.setAttribute('data-ref-id', id);
      frag.appendChild(a);

      last = re.lastIndex;
    }

    if (!frag) return;
    var after = text.slice(last);
    if (after) frag.appendChild(document.createTextNode(after));
    node.parentNode.replaceChild(frag, node);
  });
}

function clearCommentHighlights() {
  document.querySelectorAll('.comment-referenced').forEach(function (el) {
    el.classList.remove('comment-referenced');
  });
}

function activateCommentRef(id, scroll) {
  var target = document.getElementById('comment_' + id);
  if (!target) return false;
  clearCommentHighlights();
  target.classList.add('comment-referenced');
  if (scroll) target.scrollIntoView({ block: 'nearest', behavior: 'smooth' });
  return true;
}

document.addEventListener('click', function (event) {
  var ref = event.target.closest('.comment-ref-link');
  if (!ref) return;
  var id = ref.getAttribute('data-ref-id');
  if (!activateCommentRef(id, true)) return;

  event.preventDefault();
  history.replaceState(null, '', '#comment_' + id);
});

window.addEventListener('hashchange', function () {
  var m = (window.location.hash || '').match(/^#comment_(\d+)$/);
  if (m) activateCommentRef(m[1], true);
});
