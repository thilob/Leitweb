{{- define "leitweb.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "leitweb.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name (include "leitweb.name" .) | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{- define "leitweb.labels" -}}
app.kubernetes.io/name: {{ include "leitweb.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | quote }}
{{- end }}

{{- define "leitweb.selectorLabels" -}}
app.kubernetes.io/name: {{ include "leitweb.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "leitweb.scheduling" -}}
{{- $selector := deepCopy (default dict .nodeSelector) }}
{{- with .nodeHostname }}
  {{- $existing := get $selector "kubernetes.io/hostname" }}
  {{- if and $existing (ne $existing .) }}
    {{- fail "nodeHostname conflicts with kubernetes.io/hostname in nodeSelector" }}
  {{- end }}
  {{- $_ := set $selector "kubernetes.io/hostname" . }}
{{- end }}
{{- with $selector }}
nodeSelector:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- with .affinity }}
affinity:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- with .tolerations }}
tolerations:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- with .topologySpreadConstraints }}
topologySpreadConstraints:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

