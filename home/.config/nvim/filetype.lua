vim.filetype.add({
  extension = {
    tf = "terraform",
    tofu = "terraform",
    tfvars = "terraform-vars",
    tofuvars = "terraform-vars",
  },
  filename = {
    ["compose.yaml"] = "yaml.docker-compose",
    ["compose.yml"] = "yaml.docker-compose",
    ["docker-compose.yaml"] = "yaml.docker-compose",
    ["docker-compose.yml"] = "yaml.docker-compose",
  },
})
