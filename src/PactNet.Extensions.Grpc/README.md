# PactNet.Extensions.Grpc

A fluent wrapper for unary gRPC Pact V4 interactions using the Pact protobuf plugin.

This package is built on PactNet 5.1.0 and provides synchronous unary gRPC consumer 
contract testing through a simple, fluent API.

## Installation

```bash
dotnet add package PactNet.Extensions.Grpc
```

## Quick Start

```csharp
using PactNet;
using PactNet.Extensions.Grpc;

using var pact = Pact.V4("Greeter Client", "Greeter Service", new PactConfig())
    .WithGrpcInteractions(pluginVersion: "0.8.0");

pact.UponReceiving("a greeting")
    .Given("the greeter is available")
    .WithRequest("path/to/greeter.proto", "Greeter", "SayHello",
        new { name = "matching(equalTo, 'foo')" })
    .WillRespond()
    .WithBody(new { message = "matching(equalTo, 'Hello foo')" });

await pact.VerifyAsync(async context =>
{
    var client = new GreeterClient(context.MockServerUri);
    var response = await client.SayHello("foo");
    Assert.Equal("Hello foo", response.Message);
});
```

## Documentation

- **[Samples](../../samples/Grpc/README.md)**: Complete working examples
- **[Main Repository](https://github.com/pact-foundation/pact-net-extensions)**: Setup, testing, and contribution guidelines