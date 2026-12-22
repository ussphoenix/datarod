import os
from uuid import uuid4

from django.db import models
from django.utils.deconstruct import deconstructible


# A class rather than a function, so Django can write it into migrations
@deconstructible
class RandomUploadPath:
    """When used with a ImageField or FileField, returns
    an upload path with a randomly generated filename.

    Example:

        class MyModel(models.Model):
            my_image = models.ImageField(upload_to=RandomUploadPath("files"), null=True, blank=True)
    """

    def __init__(self, path: str):
        self.path = path

    def __call__(self, instance: models.Model, filename: str) -> str:
        ext = filename.split(".")[-1]
        return os.path.join(self.path, f"{uuid4().hex}.{ext}")
