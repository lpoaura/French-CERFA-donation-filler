from import_export import fields, resources

from .models import Companies, PrivateIndividual


class CompaniesExportResource(resources.ModelResource):
    declarative_structure = fields.Field(
        attribute="declarative_structure__label",
        column_name="DT",
    )
    order_number = fields.Field(
        attribute="order_number",
        column_name="Numéro d'ordre",
    )
    label = fields.Field(
        attribute="label",
        column_name="Nom",
    )
    total_donation = fields.Field(
        attribute="total_donation",
        column_name="Total (€)",
    )
    date_start = fields.Field(
        attribute="date_start",
        column_name="Date du don",
    )
    donation_object = fields.Field(
        attribute="donation_object",
        column_name="Objet du don",
    )

    class Meta:
        model = Companies
        fields = (
            "declarative_structure",
            "order_number",
            "label",
            "total_donation",
            "date_start",
            "donation_object",
        )
        export_order = fields


class PrivateIndividualExportResource(resources.ModelResource):
    declarative_structure = fields.Field(
        attribute="declarative_structure__label",
        column_name="DT",
    )
    order_number = fields.Field(
        attribute="order_number",
        column_name="Numéro d'ordre",
    )
    full_name = fields.Field(
        attribute="full_name",
        column_name="Nom",
    )
    cash_donation = fields.Field(
        attribute="cash_donation",
        column_name="Total (€)",
    )
    date_start = fields.Field(
        attribute="date_start",
        column_name="Date du don",
    )
    donation_object = fields.Field(
        attribute="donation_object",
        column_name="Objet du don",
    )

    class Meta:
        model = PrivateIndividual
        fields = (
            "declarative_structure",
            "order_number",
            "full_name",
            "cash_donation",
            "date_start",
            "donation_object",
        )
        export_order = fields
