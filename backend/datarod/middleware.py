from pathlib import PurePosixPath

from django.conf import settings
from django.http import FileResponse


class SPAFallbackMiddleware:
    """Serve the frontend for any page path the backend does not handle"""

    # These paths keep their real 404s
    EXCLUDED_PREFIXES = ("/backend/", "/media/")

    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        response = self.get_response(request)
        if (
            response.status_code != 404
            or request.method not in ("GET", "HEAD")
            or request.path_info.startswith(self.EXCLUDED_PREFIXES)
            # A path with a file extension is a missing file, not a page
            or PurePosixPath(request.path_info).suffix
        ):
            return response

        # Absent in development, where Vite serves the frontend
        index = settings.SPA_DIR / "index.html"
        if not index.is_file():
            return response

        # This page names the latest hashed assets, so it must never be stale
        return FileResponse(
            index.open("rb"),
            content_type="text/html; charset=utf-8",
            headers={"Cache-Control": "no-cache"},
        )
