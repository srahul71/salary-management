import React, { useCallback, useEffect, useMemo, useState } from "react"
import { createRoot } from "react-dom/client"

const money = new Intl.NumberFormat("en-US", {
  style: "currency",
  currency: "USD",
  maximumFractionDigits: 0
})

function csrfToken() {
  return document.querySelector("meta[name='csrf-token']")?.content
}

async function request(path, options = {}) {
  const response = await fetch(path, {
    headers: {
      "Content-Type": "application/json",
      "X-CSRF-Token": csrfToken(),
      ...options.headers
    },
    ...options
  })

  if (!response.ok) {
    const body = await response.json().catch(() => ({}))
    throw new Error((body.errors || [ response.statusText ]).join(", "))
  }

  if (response.status === 204) return null

  return response.json()
}

function blankEmployee(departments, countries, jobTitles) {
  return {
    first_name: "",
    last_name: "",
    email: "",
    job_title: jobTitles[0] || "",
    country: countries[0] || "",
    salary: "90000",
    currency: "USD",
    hired_on: new Date().toISOString().slice(0, 10),
    department_id: departments[0]?.id || "",
    active: true
  }
}

function App({ countries, jobTitles, departments }) {
  const [employees, setEmployees] = useState([])
  const [insights, setInsights] = useState(null)
  const [selectedCountry, setSelectedCountry] = useState(countries[0])
  const [selectedJobTitle, setSelectedJobTitle] = useState(jobTitles[0])
  const [form, setForm] = useState(() => blankEmployee(departments, countries, jobTitles))
  const [editingId, setEditingId] = useState(null)
  const [error, setError] = useState("")

  const loadEmployees = useCallback(async () => {
    setEmployees(await request("/api/employees"))
  }, [])

  const loadInsights = useCallback(async () => {
    const params = new URLSearchParams({ country: selectedCountry, job_title: selectedJobTitle })
    setInsights(await request(`/api/salary_insights?${params}`))
  }, [selectedCountry, selectedJobTitle])

  useEffect(() => {
    loadEmployees().catch((err) => setError(err.message))
  }, [loadEmployees])

  useEffect(() => {
    loadInsights().catch((err) => setError(err.message))
  }, [loadInsights])

  const departmentNameById = useMemo(() => (
    Object.fromEntries(departments.map((department) => [ String(department.id), department.name ]))
  ), [departments])

  function updateField(event) {
    const { name, value, type, checked } = event.target
    setForm((current) => ({ ...current, [name]: type === "checkbox" ? checked : value }))
  }

  async function submitEmployee(event) {
    event.preventDefault()
    setError("")

    try {
      const path = editingId ? `/api/employees/${editingId}` : "/api/employees"
      const method = editingId ? "PATCH" : "POST"
      await request(path, { method, body: JSON.stringify({ employee: form }) })
      setForm(blankEmployee(departments, countries, jobTitles))
      setEditingId(null)
      await loadEmployees()
      await loadInsights()
    } catch (err) {
      setError(err.message)
    }
  }

  function editEmployee(employee) {
    setEditingId(employee.id)
    setForm({
      first_name: employee.first_name,
      last_name: employee.last_name,
      email: employee.email,
      job_title: employee.job_title,
      country: employee.country,
      salary: employee.salary,
      currency: employee.currency,
      hired_on: employee.hired_on,
      department_id: employee.department_id,
      active: employee.active
    })
  }

  async function deleteEmployee(employee) {
    setError("")
    await request(`/api/employees/${employee.id}`, { method: "DELETE" })
    await loadEmployees()
    await loadInsights()
  }

  return (
    React.createElement("main", { className: "app-shell" },
      React.createElement("section", { className: "workspace" },
        React.createElement("header", { className: "topbar" },
          React.createElement("div", null,
            React.createElement("p", { className: "eyebrow" }, "HR Salary Operations"),
            React.createElement("h1", null, "Salary Management")
          ),
          React.createElement("div", { className: "filters" },
            React.createElement("select", { value: selectedCountry, onChange: (event) => setSelectedCountry(event.target.value), "aria-label": "Country" },
              countries.map((country) => React.createElement("option", { key: country, value: country }, country))
            ),
            React.createElement("select", { value: selectedJobTitle, onChange: (event) => setSelectedJobTitle(event.target.value), "aria-label": "Job title" },
              jobTitles.map((title) => React.createElement("option", { key: title, value: title }, title))
            )
          )
        ),
        error && React.createElement("div", { className: "alert" }, error),
        React.createElement(InsightStrip, { insights }),
        React.createElement("div", { className: "content-grid" },
          React.createElement(EmployeeForm, {
            form,
            departments,
            countries,
            jobTitles,
            editingId,
            onChange: updateField,
            onSubmit: submitEmployee,
            onCancel: () => {
              setEditingId(null)
              setForm(blankEmployee(departments, countries, jobTitles))
            }
          }),
          React.createElement(EmployeeTable, { employees, onEdit: editEmployee, onDelete: deleteEmployee, departmentNameById })
        )
      )
    )
  )
}

function InsightStrip({ insights }) {
  const cards = [
    [ "Employees", insights?.employee_count || 0 ],
    [ "Minimum", money.format((insights?.min_salary_cents || 0) / 100) ],
    [ "Average", money.format((insights?.average_salary_cents || 0) / 100) ],
    [ "Maximum", money.format((insights?.max_salary_cents || 0) / 100) ],
    [ "Avg by Title", money.format((insights?.average_job_title_salary_cents || 0) / 100) ]
  ]

  return React.createElement("div", { className: "insight-strip" },
    cards.map(([ label, value ]) => (
      React.createElement("article", { className: "metric", key: label },
        React.createElement("span", null, label),
        React.createElement("strong", null, value)
      )
    ))
  )
}

function EmployeeForm({ form, departments, countries, jobTitles, editingId, onChange, onSubmit, onCancel }) {
  return React.createElement("form", { className: "panel employee-form", onSubmit },
    React.createElement("h2", null, editingId ? "Update Employee" : "Add Employee"),
    React.createElement("div", { className: "form-grid" },
      React.createElement(Input, { label: "First name", name: "first_name", value: form.first_name, onChange }),
      React.createElement(Input, { label: "Last name", name: "last_name", value: form.last_name, onChange }),
      React.createElement(Input, { label: "Email", name: "email", type: "email", value: form.email, onChange }),
      React.createElement(Select, { label: "Job title", name: "job_title", value: form.job_title, onChange, options: jobTitles }),
      React.createElement(Select, { label: "Country", name: "country", value: form.country, onChange, options: countries }),
      React.createElement(Input, { label: "Salary", name: "salary", type: "number", min: "1", value: form.salary, onChange }),
      React.createElement(Input, { label: "Hired on", name: "hired_on", type: "date", value: form.hired_on, onChange }),
      React.createElement("label", null,
        "Department",
        React.createElement("select", { name: "department_id", value: form.department_id, onChange },
          departments.map((department) => React.createElement("option", { key: department.id, value: department.id }, department.name))
        )
      )
    ),
    React.createElement("label", { className: "checkline" },
      React.createElement("input", { type: "checkbox", name: "active", checked: form.active, onChange }),
      "Active employee"
    ),
    React.createElement("div", { className: "actions" },
      React.createElement("button", { type: "submit" }, editingId ? "Save changes" : "Create employee"),
      editingId && React.createElement("button", { type: "button", className: "secondary", onClick: onCancel }, "Cancel")
    )
  )
}

function Input({ label, ...props }) {
  return React.createElement("label", null, label, React.createElement("input", { required: true, ...props }))
}

function Select({ label, options, ...props }) {
  return React.createElement("label", null,
    label,
    React.createElement("select", props, options.map((option) => React.createElement("option", { key: option, value: option }, option)))
  )
}

function EmployeeTable({ employees, onEdit, onDelete }) {
  return React.createElement("section", { className: "panel table-panel" },
    React.createElement("div", { className: "panel-heading" },
      React.createElement("h2", null, "Employees"),
      React.createElement("span", null, `${employees.length} latest`)
    ),
    React.createElement("div", { className: "table-wrap" },
      React.createElement("table", null,
        React.createElement("thead", null,
          React.createElement("tr", null,
            [ "Name", "Title", "Country", "Department", "Salary", "" ].map((heading) => React.createElement("th", { key: heading }, heading))
          )
        ),
        React.createElement("tbody", null,
          employees.map((employee) => React.createElement("tr", { key: employee.id },
            React.createElement("td", null, React.createElement("strong", null, employee.full_name), React.createElement("small", null, employee.email)),
            React.createElement("td", null, employee.job_title),
            React.createElement("td", null, employee.country),
            React.createElement("td", null, employee.department_name),
            React.createElement("td", null, money.format(employee.salary_cents / 100)),
            React.createElement("td", { className: "row-actions" },
              React.createElement("button", { type: "button", className: "secondary", onClick: () => onEdit(employee) }, "Edit"),
              React.createElement("button", { type: "button", className: "danger", onClick: () => onDelete(employee) }, "Delete")
            )
          ))
        )
      )
    )
  )
}

document.addEventListener("turbo:load", () => {
  const element = document.getElementById("salary-app")
  if (!element || element.dataset.mounted) return

  element.dataset.mounted = "true"
  createRoot(element).render(React.createElement(App, {
    countries: JSON.parse(element.dataset.countries),
    jobTitles: JSON.parse(element.dataset.jobTitles),
    departments: JSON.parse(element.dataset.departments)
  }))
})
