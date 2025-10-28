from logging_setting import setup_logging
from update_contacts import get_contacts
import logging

setup_logging()
logger = logging.getLogger(__name__)


def hubspot_cron(request):
    """Cloud Function entry point for HubSpot cron job."""
    try:
        get_contacts()
        return {"status": "success", "message": "HubSpot job executed"}, 200
    except Exception as e:
        return {"status": "error", "message": str(e)}, 500