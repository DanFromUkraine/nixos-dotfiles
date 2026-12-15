{
  config,
  ...
}:
{
  programs.opencode = {
    enable = true;

    settings = {
      "$schema" = "https://opencode.ai/config.json";

      plugins = [
        "@cortexkit/opencode-antigravity-auth@3.2.14"
      ];

      model = "opencode-go/deepseek-v4.1-flash";

      instructions = [ "~/.config/opencode/aws-starter-rules.md" ];

      providers = {
        amazon-bedrock = {
          name = "Amazon Bedrock";
          settings = {
            region = "eu-north-1";
            profile = "default";
          };
        };
        kimi = {
          name = "kimi";
          package = "@opencode/ai/providers/openai-compatible";
          settings = {
            baseURL = "https://api.kimi.ai/coding/v1";
            apiKey = "KIMI_API_KEY";
          };
        };
        engy = {
          name = "engy";
          package = "@opencode/ai/providers/openai-compatible";
          settings = {
            baseURL = "https://api.engy.ai/v1";
            apiKey = "ENGY_API_KEY";
          };
        };
      };

      mcp.servers.exa = {
        type = "remote";
        url = "https://mcp.exa.ai/mcp?tools=web_search_exa,web_fetch_exa,web_search_advanced_exa&defaultSearchType=lite";
        oauth = false;
        headers."x-api-key" = "{env:EXA_API_KEY}";
      };

      mcp.servers.aws-mcp = {
        type = "local";
        command = [
          "/home/linkava/.local/bin/uvx"
          "mcp-proxy-for-aws-cli@latest"
          "https://aws-mcp.us-east-1.api.aws/mcp"
          "--metadata"
          "INSTALL_SOURCE=aws-cli"
        ];
        environment.AWS_MCP_PROXY_PROFILES = "default";
      };
    };

  };

  xdg.configFile = {
    "opencode/AGENTS.md".source = ./assets/baseAgentsInstructions.md;
    "opencode/aws-starter-rules.md".source = ./assets/aws-starter-rules.md;
    "opencode/skills/quick-research/SKILL.md".source = ./assets/skills/research/index.md;
    "opencode/skills/deep-research/SKILL.md".source = ./assets/skills/deep-research/SKILL.md;
    "opencode/skills/deep-research/references/evidence-card.md".source =
      ./assets/skills/deep-research/references/evidence-card.md;
    "opencode/skills/deep-research/references/report-template.md".source =
      ./assets/skills/deep-research/references/report-template.md;
    "opencode/skills/deep-research/references/scout.md".source =
      ./assets/skills/deep-research/references/scout.md;
    "opencode/skills/deep-research/references/verifier.md".source =
      ./assets/skills/deep-research/references/verifier.md;
    "opencode/skills/explain/SKILL.md".source = ./assets/skills/explain/index.md;
    "opencode/skills/merge-migration/SKILL.md".source = ./assets/skills/merge-migration/index.md;
  };
}
