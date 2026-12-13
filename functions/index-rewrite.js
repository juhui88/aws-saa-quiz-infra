// CloudFront Function (viewer-request)
// /all/ -> /all/index.html, /all -> /all/index.html, files with an extension are left alone.
function handler(event) {
  var request = event.request;
  var uri = request.uri;
  if (uri.endsWith('/')) {
    request.uri = uri + 'index.html';
  } else if (!uri.split('/').pop().includes('.')) {
    request.uri = uri + '/index.html';
  }
  return request;
}
