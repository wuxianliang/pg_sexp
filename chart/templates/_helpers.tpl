{{/*
Expand the name of the chart.
*/}}
{{- define "pg-sexp-cluster.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "pg-sexp-cluster.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "pg-sexp-cluster.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "pg-sexp-cluster.labels" -}}
helm.sh/chart: {{ include "pg-sexp-cluster.chart" . }}
{{ include "pg-sexp-cluster.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "pg-sexp-cluster.selectorLabels" -}}
app.kubernetes.io/name: {{ include "pg-sexp-cluster.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "pg-sexp-cluster.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "pg-sexp-cluster.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Access node name
*/}}
{{- define "pg-sexp-cluster.access.name" -}}
{{- printf "%s-access" (include "pg-sexp-cluster.fullname" .) }}
{{- end }}

{{/*
Data node name
*/}}
{{- define "pg-sexp-cluster.data.name" -}}
{{- printf "%s-data" (include "pg-sexp-cluster.fullname" .) }}
{{- end }}

{{/*
Generate data node hostnames for access node registration
*/}}
{{- define "pg-sexp-cluster.dataNodeList" -}}
{{- $fullname := include "pg-sexp-cluster.data.name" . -}}
{{- $replicas := int .Values.data.replicas -}}
{{- $namespace := .Release.Namespace -}}
{{- $nodes := list -}}
{{- range $i := until $replicas -}}
{{- $nodes = append $nodes (printf "%s-%d.%s-headless.%s.svc.cluster.local" $fullname $i $fullname $namespace) -}}
{{- end -}}
{{- join "," $nodes -}}
{{- end }}
