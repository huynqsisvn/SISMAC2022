using Newtonsoft.Json;
using System;

namespace POImexInv.JData
{
  public class Signing
  {
    public string Subject;
    [JsonProperty("SigningTime")]
    public DateTimeOffset SigningTime;
  }
}
