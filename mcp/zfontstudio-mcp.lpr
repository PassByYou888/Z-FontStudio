{ Z-FontStudio MCP server entry point (stdio) }

program zfontstudio_mcp;

{$MODE DELPHI}
{$H+}
{$CODEPAGE UTF8}

uses
  SysUtils, Z.FontStudio.MCP;

begin
  SetMultiByteConversionCodePage(CP_UTF8);
  RunMCPServer;
end.