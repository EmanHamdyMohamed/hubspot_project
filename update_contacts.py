from hubspot import HubSpot
from hubspot.crm.contacts import (
    PublicObjectSearchRequest, SimplePublicObjectInput
)
from hubspot.crm.contacts.exceptions import ApiException
from config import Settings

settings = Settings()
api_client = HubSpot(access_token=settings.HUBSPOT_ACCESS_TOKEN)



def get_user_id_by_email(email: str):
    """Get HubSpot user ID by email"""
    try:
        users = api_client.settings.users.users_api.get_page()
        email_filter = settings.HUBSPOT_USER_EMAIL
        user_id = next((user.id for user in users.results if user.email == email), None)
        return user_id
    except Exception as e:
        print(f"Error getting user ID: {e}")
        return None


def get_contacts():
    """Get all contacts with pagination"""
    # First get the user ID for the email
    user_id = get_user_id_by_email("emanhamdy645@gmail.com")
    if not user_id:
        print("Could not find user ID for email")
        return
    print(f"Found user ID: {user_id}")
    # Search for contacts by email
    public_object_search_request = PublicObjectSearchRequest(
        filter_groups=[
            {
                "filters": [
                    {
                        "value": str(user_id),
                        "propertyName": "hubspot_owner_id",
                        "operator": "EQ"
                    }
                ]
            }
        ],
        properties=[
            "hs_owner_id",
            "hubspot_owner_id",
            "firstname",
            "lastname",
            "app_increment"
        ],
        limit=10
    )
    try:
        api_response = api_client.crm.contacts.search_api.do_search(
            public_object_search_request=public_object_search_request
        )
        for contact in api_response.results:
            props = contact.properties
            update_contact_property(contact.id, props.get('app_increment'))
            print(props)
    except ApiException as e:
        print("Exception when calling search_api->do_search: %s\n" % e)


def update_contact_property(contact_id: str, app_increment: int | None):
    """Update a single property on a contact"""
    if not app_increment:
        app_increment = 0
    app_increment = int(app_increment) + 1
    update_data = SimplePublicObjectInput(
        properties={'app_increment': app_increment}
    )
    updated = api_client.crm.contacts.basic_api.update(
        contact_id=contact_id,
        simple_public_object_input=update_data
    )
    return updated
