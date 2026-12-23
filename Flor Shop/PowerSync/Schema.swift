import Foundation
import PowerSync

// MARK: - Subscriptions
nonisolated let SuscriptionTable = Table(
    name: "subscriptions",
    columns: [
        .text("subscription_cic"),
        .text("company_id"),
        .text("plan_id"),
        .text("status"),
        .text("start_at"),
        .text("end_at"),
        .integer("cancel_at_period_end"),
        .text("created_at"),
        .text("updated_at")
    ],
    indexes: [
        Index(name: "idx_subscriptions_company_id", columns: [IndexedColumn.ascending("company_id")]),
        Index(name: "idx_subscriptions_plan_id", columns: [IndexedColumn.ascending("plan_id")]),
        Index(name: "idx_subscriptions_subscription_cic", columns: [IndexedColumn.ascending("subscription_cic")])
    ]
)

// MARK: - Plans
nonisolated let PlanTable = Table(
    name: "plans",
    columns: [
        .text("plan_cic"),
        .text("name"),
        .text("description"),
        .integer("price"),
        .text("currency"),
        .text("interval"),
        .integer("is_active"),
        .text("created_at"),
        .text("updated_at")
    ],
    indexes: [
        Index(name: "idx_plans_plan_cic", columns: [IndexedColumn.ascending("plan_cic")])
    ]
)

// MARK: - Plan Features
nonisolated let PlanFeatureTable = Table(
    name: "plan_features",
    columns: [
        .text("plan_id"),
        .text("key"),
        .text("label"),
        .integer("is_web_visible"),
        .integer("value_int"),
        .text("value_string"),
        .integer("value_bool"),
        .text("created_at"),
        .text("updated_at")
    ],
    indexes: [
        Index(name: "idx_plan_features_plan_id", columns: [IndexedColumn.ascending("plan_id")]),
        Index(name: "idx_plan_features_key", columns: [IndexedColumn.ascending("key")])
    ]
)

// MARK: - Companies
nonisolated let CompaniesTable = Table(
    name: "companies",
    columns: [
        .text("owner_employee_id"),
        .text("company_cic"),
        .text("company_name"),
        .text("ruc"),
        .text("created_at"),
        .text("updated_at")
    ],
    indexes: [
        Index(name: "idx_companies_company_cic", columns: [IndexedColumn.ascending("company_cic")]),
        Index(name: "idx_companies_owner_employee_id", columns: [IndexedColumn.ascending("owner_employee_id")])
    ]
)

// MARK: - Customers
nonisolated let CustomersTable = Table(
    name: "customers",
    columns: [
        .text("customer_cic"),
        .integer("is_active"),
        .text("name"),
        .text("last_name"),
        .integer("total_debt"),
        .integer("credit_score"),
        .integer("credit_days"),
        .text("date_limit"),
        .text("last_date_purchase"),
        .text("first_date_purchase_with_credit"),
        .text("phone_number"),
        .integer("credit_limit"),
        .integer("is_credit_limit_active"),
        .integer("is_credit_limit"),
        .integer("is_date_limit_active"),
        .integer("is_date_limit"),
        .text("image_url"),
        .text("company_id"),
        .text("created_at"),
        .text("updated_at")
    ],
    indexes: [
        Index(name: "idx_customers_company_id", columns: [IndexedColumn.ascending("company_id")]),
        Index(name: "idx_customers_customer_cic", columns: [IndexedColumn.ascending("customer_cic")])
    ]
)

// MARK: - Employees
nonisolated let EmployeesTable = Table(
    name: "employees",
    columns: [
        .text("employee_cic"),
        .text("name"),
        .text("last_name"),
        .text("phone_number"),
        .text("image_url"),
        .text("created_at"),
        .text("updated_at")
    ],
    indexes: [
        Index(name: "idx_employees_employee_cic", columns: [IndexedColumn.ascending("employee_cic")])
    ]
)

// MARK: - Employee Subsidiaries
nonisolated let EmployeesSubsidiariesTable = Table(
    name: "employee_subsidiaries",
    columns: [
        .text("employee_id"),
        .text("subsidiary_id"),
        .text("role_id"),
        .integer("is_active"),
        .text("created_at"),
        .text("updated_at")
    ],
    indexes: [
        Index(name: "idx_employee_subsidiaries_employee_id", columns: [IndexedColumn.ascending("employee_id")]),
        Index(name: "idx_employee_subsidiaries_subsidiary_id", columns: [IndexedColumn.ascending("subsidiary_id")]),
        Index(name: "idx_employee_subsidiaries_role_id", columns: [IndexedColumn.ascending("role_id")])
    ]
)

// MARK: - Employee Identities
nonisolated let EmployeeIdentitiesTable = Table(
    name: "employee_identities",
    columns: [
        .text("employee_id"),
        .text("provider"),
        .text("provider_id"),
        .text("email"),
        .text("created_at"),
        .text("updated_at")
    ],
    indexes: [
        Index(name: "idx_employee_identities_employee_id", columns: [IndexedColumn.ascending("employee_id")]),
        Index(name: "idx_employee_identities_provider_id", columns: [IndexedColumn.ascending("provider_id")])
    ]
)

// MARK: - Roles
nonisolated let RolesTable = Table(
    name: "roles",
    columns: [
        .text("subsidiary_id"),
        .text("role_cic"),
        .text("role_name"),
        .integer("is_system_role"),
        .integer("is_active"),
        .text("created_at"),
        .text("updated_at")
    ],
    indexes: [
        Index(name: "idx_roles_subsidiary_id", columns: [IndexedColumn.ascending("subsidiary_id")]),
        Index(name: "idx_roles_role_cic", columns: [IndexedColumn.ascending("role_cic")])
    ]
)

// MARK: - Permissions
nonisolated let PermissionsTable = Table(
    name: "permissions",
    columns: [
        .text("permission_cic"),
        .text("name"),
        .text("key"),
        .text("created_at"),
        .text("updated_at")
    ],
    indexes: [
        Index(name: "idx_permissions_permission_cic", columns: [IndexedColumn.ascending("permission_cic")]),
        Index(name: "idx_permissions_key", columns: [IndexedColumn.ascending("key")])
    ]
)

// MARK: - Role Permissions
nonisolated let RolePermissionsTable = Table(
    name: "role_permissions",
    columns: [
        .text("role_id"),
        .text("permission_id"),
        .text("created_at"),
        .text("updated_at")
    ],
    indexes: [
        Index(name: "idx_role_permissions_role_id", columns: [IndexedColumn.ascending("role_id")]),
        Index(name: "idx_role_permissions_permission_id", columns: [IndexedColumn.ascending("permission_id")])
    ]
)

// MARK: - Products
nonisolated let ProductsTable = Table(
    name: "products",
    columns: [
        .text("product_cic"),
        .text("bar_code"),
        .text("product_name"),
        .text("unit_type"),
        .text("image_url"),
        .text("company_id"),
        .text("created_at"),
        .text("updated_at")
    ],
    indexes: [
        Index(name: "idx_products_company_id", columns: [IndexedColumn.ascending("company_id")]),
        Index(name: "idx_products_product_cic", columns: [IndexedColumn.ascending("product_cic")]),
        Index(name: "idx_products_bar_code", columns: [IndexedColumn.ascending("bar_code")])
    ]
)

// MARK: - Product Subsidiaries
nonisolated let ProductSubsidiaryTable = Table(
    name: "product_subsidiaries",
    columns: [
        .text("product_id"),
        .text("subsidiary_id"),
        .integer("is_active"),
        .text("expiration_date"),
        .integer("quantity_stock"),
        .integer("unit_cost"),
        .integer("unit_price"),
        .text("created_at"),
        .text("updated_at")
    ],
    indexes: [
        Index(name: "idx_product_subsidiaries_product_id", columns: [IndexedColumn.ascending("product_id")]),
        Index(name: "idx_product_subsidiaries_subsidiary_id", columns: [IndexedColumn.ascending("subsidiary_id")])
    ]
)

// MARK: - Subsidiaries
nonisolated let SubsidiariesTable = Table(
    name: "subsidiaries",
    columns: [
        .text("company_id"),
        .text("subsidiary_cic"),
        .text("name"),
        .integer("is_active"),
        .text("image_url"),
        .text("created_at"),
        .text("updated_at")
    ],
    indexes: [
        Index(name: "idx_subsidiaries_company_id", columns: [IndexedColumn.ascending("company_id")]),
        Index(name: "idx_subsidiaries_subsidiary_cic", columns: [IndexedColumn.ascending("subsidiary_cic")])
    ]
)

// MARK: - Sales
nonisolated let SalesTable = Table(
    name: "sales",
    columns: [
        .text("payment_type"),
        .text("sale_date"),
        .integer("total"),
        .integer("total_charged"),
        .integer("rounding_difference"),
        .text("employee_subsidiary_id"),
        .text("customer_id"),
        .text("created_at"),
        .text("updated_at")
    ],
    indexes: [
        Index(name: "idx_sales_employee_subsidiary_id", columns: [IndexedColumn.ascending("employee_subsidiary_id")]),
        Index(name: "idx_sales_customer_id", columns: [IndexedColumn.ascending("customer_id")])
    ]
)

// MARK: - Sale Details
nonisolated let SaleDetailsTable = Table(
    name: "sale_details",
    columns: [
        .text("sale_id"),
        .text("product_name"),
        .text("bar_code"),
        .integer("quantity_sold"),
        .integer("subtotal"),
        .text("unit_type"),
        .integer("unit_cost"),
        .integer("unit_price"),
        .text("image_url"),
        .text("created_at"),
        .text("updated_at")
    ],
    indexes: [
        Index(name: "idx_sale_details_sale_id", columns: [IndexedColumn.ascending("sale_id")]),
        Index(name: "idx_sale_details_bar_code", columns: [IndexedColumn.ascending("bar_code")])
    ]
)

// MARK: - FlorShopCoreSchema
nonisolated let FlorShopCoreSchema = Schema(
    tables: [
        SuscriptionTable,
        PlanTable,
        PlanFeatureTable,
        CompaniesTable,
        CustomersTable,
        EmployeesTable,
        EmployeesSubsidiariesTable,
        EmployeeIdentitiesTable,
        RolesTable,
        PermissionsTable,
        RolePermissionsTable,
        ProductsTable,
        ProductSubsidiaryTable,
        SubsidiariesTable,
        SalesTable,
        SaleDetailsTable
    ]
)
