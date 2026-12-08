# Single authority for the matrix, version pins and base digests.
# Dockerfiles must not carry literal versions.

variable "REGISTRY" {
  default = "docker.io/shuwariafrica"
}

variable "SBT_VERSION" {
  default = "2.1.2"
}

# Must change with SBT_VERSION; the ci pins job fails a PR where the two disagree.
variable "SBT_SHA256" {
  default = "e6e647d04c8308507080993b0f41bed7e6a2964a3fc3482feeb52514930a8c64"
}

# Mirror override; SBT_SHA256 is verified whatever the origin.
variable "SBT_BASE_URL" {
  default = "https://github.com/sbt/sbt/releases/download"
}

# The docker exporter cannot carry attestations, so the pull-request path sets
# ATTEST=false. `--set '*.attest='` does NOT clear the list — it survives the override.
variable "ATTEST" {
  default = "true"
}

# The digest builds; the tag is informational. Tracked by .github/renovate.json.
variable "BASE_EL10" {
  default = "oraclelinux:10@sha256:7e4ed345e5f37d9d62dc0064de7d0a419251fd6e96ff7c01f22c8bfe1767bd84"
}
variable "BASE_ALPINE" {
  default = "alpine:3.25@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc"
}
variable "BASE_ALPINE_EDGE" {
  default = "alpine:edge@sha256:2dea97a48e36f00d50cb2bb9dda99384da355affd1e2041e85dcf20321d9cc83"
}
variable "BASE_UBUNTU26" {
  default = "ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd"
}
variable "BASE_FEDORA" {
  default = "fedora:latest@sha256:a7d72ba2745b100a3351087472e5ee7b2450af7cf331e7673007e3817612839c"
}
variable "BASE_RAWHIDE" {
  default = "fedora:rawhide@sha256:78bb31de333664aa76c4bf54306791cd294c0bd4fbcfc4346e2286261de544c4"
}
variable "BASE_OPENSUSE" {
  default = "opensuse/tumbleweed:latest@sha256:5f17437a9fade81a4a216cacf1996430daf83d62ea1bd55ed290bac0f5dff7ac"
}

# The support matrix. CI derives its build matrix from `bake --print`, so a cell absent
# here is never built and never published.
#
# 21 and 25 only, matching the Scala CI's JDK_RELEASE and JDK_CURRENT. A distribution
# shipping 17 does not earn it a cell.
#
# Establish a cell by installing the distribution's JDK package in that base, not by
# listing it: a listing reflects what the repositories advertise, not what resolves.
jdks_el10        = ["21", "25"]
jdks_alpine      = ["21", "25"]
jdks_alpine_edge = ["21", "25"]
jdks_ubuntu26    = ["21", "25"]
jdks_fedora      = ["25"]
jdks_rawhide     = ["25"]
jdks_opensuse    = ["21", "25"]

target "_common" {
  platforms = ["linux/amd64", "linux/arm64"]
  attest = ATTEST == "true" ? [
    "type=provenance,mode=max",
    "type=sbom",
  ] : []
  args = {
    SBT_VERSION  = SBT_VERSION
    SBT_SHA256   = SBT_SHA256
    SBT_BASE_URL = SBT_BASE_URL
  }
}

target "el10" {
  matrix     = { jdk = jdks_el10 }
  name       = "el10-jdk${jdk}"
  inherits   = ["_common"]
  dockerfile = "el10.jdk.Dockerfile"
  args       = { BASE_IMAGE = BASE_EL10, JDK_VERSION = jdk }
  tags       = ["${REGISTRY}/el10-jdk:${jdk}"]
}

target "alpine" {
  matrix     = { jdk = jdks_alpine }
  name       = "alpine-jdk${jdk}"
  inherits   = ["_common"]
  dockerfile = "alpine.jdk.Dockerfile"
  args       = { BASE_IMAGE = BASE_ALPINE, JDK_VERSION = jdk }
  tags       = ["${REGISTRY}/alpine-jdk:${jdk}"]
}

target "alpine-edge" {
  matrix     = { jdk = jdks_alpine_edge }
  name       = "alpine-edge-jdk${jdk}"
  inherits   = ["_common"]
  dockerfile = "alpine.jdk.Dockerfile"
  args       = { BASE_IMAGE = BASE_ALPINE_EDGE, JDK_VERSION = jdk }
  tags       = ["${REGISTRY}/alpine-edge-jdk:${jdk}"]
}

target "ubuntu26" {
  matrix     = { jdk = jdks_ubuntu26 }
  name       = "ubuntu26-jdk${jdk}"
  inherits   = ["_common"]
  dockerfile = "ubuntu26.jdk.Dockerfile"
  args       = { BASE_IMAGE = BASE_UBUNTU26, JDK_VERSION = jdk }
  tags       = ["${REGISTRY}/ubuntu26-jdk:${jdk}"]
}

target "fedora" {
  matrix     = { jdk = jdks_fedora }
  name       = "fedora-jdk${jdk}"
  inherits   = ["_common"]
  dockerfile = "fedora.jdk.Dockerfile"
  args       = { BASE_IMAGE = BASE_FEDORA, JDK_VERSION = jdk }
  tags       = ["${REGISTRY}/fedora-jdk:${jdk}"]
}

target "rawhide" {
  matrix     = { jdk = jdks_rawhide }
  name       = "rawhide-jdk${jdk}"
  inherits   = ["_common"]
  dockerfile = "fedora.jdk.Dockerfile"
  args       = { BASE_IMAGE = BASE_RAWHIDE, JDK_VERSION = jdk }
  tags       = ["${REGISTRY}/rawhide-jdk:${jdk}"]
}

target "opensuse" {
  matrix     = { jdk = jdks_opensuse }
  name       = "opensuse-jdk${jdk}"
  inherits   = ["_common"]
  dockerfile = "opensuse.jdk.Dockerfile"
  args       = { BASE_IMAGE = BASE_OPENSUSE, JDK_VERSION = jdk }
  tags       = ["${REGISTRY}/opensuse-jdk:${jdk}"]
}

group "default" {
  targets = ["el10", "alpine", "alpine-edge", "ubuntu26", "fedora", "rawhide", "opensuse"]
}
