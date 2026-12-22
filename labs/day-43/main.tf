terraform {
  required_providers {
    local = {
      source = "hashicorp/local"
    }
  }
}

resource "local_file" "greeting" {
  filename = "${path.module}/hello.txt"
  content  = "Hello again"
}

resource "local_file" "second" {
  filename = "${path.module}/second.txt"
  content  = "Second file"
}
