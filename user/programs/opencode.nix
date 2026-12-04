{
  config,
  ...
}:
{
  programs.opencode = {
    enable = true;

    settings = {
      "$schema" = "https://opencode.ai/config.json";

      model = "engy/deepseek-v4.1-flash";

      # Deep-research runs keep their artifacts outside the project worktree.
      permissions = [
        {
          action = "external_directory";
          resource = "/tmp/opencode";
          effect = "allow";
        }
        {
          action = "external_directory";
          resource = "/tmp/opencode/deep-research";
          effect = "allow";
        }
        {
          action = "external_directory";
          resource = "/tmp/opencode/deep-research/*";
          effect = "allow";
        }
        {
          action = "read";
          resource = "/tmp/opencode/deep-research";
          effect = "allow";
        }
        {
          action = "read";
          resource = "/tmp/opencode/deep-research/*";
          effect = "allow";
        }
        {
          action = "edit";
          resource = "/tmp/opencode/deep-research";
          effect = "allow";
        }
        {
          action = "edit";
          resource = "/tmp/opencode/deep-research/*";
          effect = "allow";
        }
      ];

      agents.chat = {
        description = "ChatGPT-like chat: no local access, web only";
        mode = "primary";
        model = "engy/deepseek-v4.1-flash";

        system = ''
          You are a general-purpose chat assistant.
          Answer directly and concisely, like a chat product.
          You have NO access to the user's files, shell, or computer.
          You may use web search/fetch only when current information is genuinely needed.
          Do not describe plans, steps, or tool strategy. Just answer.
        '';

        permissions = [
          {
            action = "*";
            resource = "*";
            effect = "deny";
          }
          {
            action = "webfetch";
            resource = "*";
            effect = "allow";
          }
          {
            action = "websearch";
            resource = "*";
            effect = "allow";
          }
          {
            action = "question";
            resource = "*";
            effect = "allow";
          }
        ];
      };

      providers.engy = {
        name = "engy";
        package = "@opencode/ai/providers/openai-compatible";
        settings = {
          baseURL = "https://api.engy.ai/v1";
          apiKey = "ENGY_API_KEY";
        };
        models = {
          "deepseek-v4.1-flash" = {
            name = "DeepSeek V4.1 Flash";
            limit = {
              context = 1048576;
              output = 393216;
            };
            capabilities = {
              tools = true;
              input = [
                "text"
                "image"
              ];
              output = [ "text" ];
              reasoning = {
                supported = true;
                effort = [
                  "none"
                  "low"
                  "high"
                  "xhigh"
                  "max"
                ];
              };
            };
          };
        };
      };

      plugins = [
        {
          package = "@heretek-ai/opencode-searxng";
          options = {
            baseUrl = "http://127.0.0.1:2202";
            categories = "general";
            language = "all";
            safesearch = 0;
            maxResults = 8;
            timeoutMs = 30000;
          };
        }
      ];
      websearch.provider = "searxng";
    };

    commands = {
    };
  };

  xdg.configFile = {
    "opencode/AGENTS.md".source = ./assets/baseAgentsInstructions.md;
    "opencode/skills/quick-research/SKILL.md".source = ./assets/skills/research/index.md;
    "opencode/skills/deep-research/SKILL.md".source = ./assets/skills/deep-research/SKILL.md;
    "opencode/skills/deep-research/references/evidence-card.md".source = ./assets/skills/deep-research/references/evidence-card.md;
    "opencode/skills/deep-research/references/report-template.md".source = ./assets/skills/deep-research/references/report-template.md;
    "opencode/skills/deep-research/references/scout.md".source = ./assets/skills/deep-research/references/scout.md;
    "opencode/skills/deep-research/references/verifier.md".source = ./assets/skills/deep-research/references/verifier.md;
    "opencode/skills/explain/SKILL.md".source = ./assets/skills/explain/index.md;
  };
}
