from django.conf import settings
from django.views.static import serve


def media(request, path):
    """Serve publicly visible uploads (tag banners) from MEDIA_ROOT"""
    response = serve(request, path, document_root=settings.MEDIA_ROOT)
    # Uploads get a random filename, so a given URL never changes
    response["Cache-Control"] = "public, max-age=31536000"
    return response
