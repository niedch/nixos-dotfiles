[
  {
    resources = {
      cpu = true;
      memory = true;
      disk = [
        "/"
        "/mnt/raid"
      ];
    };
  }
  {
    search = {
      provider = "duckduckgo";
      target = "_blank";
    };
  }
  {
    datetime = {
      format = {
        timeStyle = "short";
        dateStyle = "short";
      };
    };
  }
]
