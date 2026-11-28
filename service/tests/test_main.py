import os
import unittest
from unittest.mock import patch

from app.main import response_for


class ResponseForTests(unittest.TestCase):
    def test_root_returns_service_name_and_running_status(self) -> None:
        with patch.dict(os.environ, {"SERVICE_NAME": "test-api"}):
            status, body = response_for("/")

        self.assertEqual(status, 200)
        self.assertEqual(body, {"service": "test-api", "status": "running"})

    def test_health_endpoints_return_ok(self) -> None:
        for path in ("/healthz", "/readyz"):
            with self.subTest(path=path):
                status, body = response_for(path)
                self.assertEqual(status, 200)
                self.assertEqual(body, {"status": "ok"})

    def test_unknown_path_returns_not_found(self) -> None:
        status, body = response_for("/missing")

        self.assertEqual(status, 404)
        self.assertEqual(body, {"error": "not found"})


if __name__ == "__main__":
    unittest.main()
