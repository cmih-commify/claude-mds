# Testing Rules

**All unit and integration tests must follow these rules.** Negative constraints are as important as positive ones.

## Structure: AAA Pattern

- **Every test MUST follow Arrange, Act, Assert.** Clearly separate: setup (Arrange), invocation (Act), verification (Assert). Use blank lines or comments if it helps readability.
- **One logical assertion focus per test.** Prefer multiple tests over one test that asserts many unrelated things.
- **Naming:** `Method_Scenario_ExpectedResult` (e.g. `GetByIdAsync_WhenNotFound_ReturnsFailure`).

## Backend (.NET)

- **Framework:** xUnit. Do NOT use NUnit or MSTest for new tests.
- **Mocking:** Use Moq for interfaces and dependencies. Do NOT use hand-rolled fakes unless the type cannot be mocked.
- **Assertions:** Use FluentAssertions (e.g. `result.IsSuccess.Should().BeTrue()`, `value.Id.Should().Be(expected)`). Do NOT use raw `Assert.Equal` for complex objects when FluentAssertions improves readability.
- **Service tests:** Mock the Refit/client layer and any ILogger; test the service logic in isolation. Do NOT call real HTTP or database in unit tests.
- **Do NOT use the repository pattern in tests** to abstract the database when the project uses Refit for data. Mock the Refit client (e.g. `IFeatureApiClient`), not a repository that does not exist in production.
- **Do NOT put business logic in controllers.** If you need to test controller behavior, test the mapping and status codes; the real logic belongs in service tests.
- **Do NOT skip failure paths.** Test both success and failure (e.g. not found, validation error) for service methods that can fail.

## Frontend (Angular)

- **Framework:** Karma + Jasmine for unit tests.
- **Every new component MUST have a companion spec file** with at least one test: "should create" (component instantiates).
- **Mock dependencies:** Use `jasmine.createSpyObj()` or TestBed `providers` with mocks. Do NOT use real HTTP or real services in unit tests unless it is an integration test.
- **Async:** Use `fakeAsync`/`tick` or `done` or `async`/`await` as appropriate; do not leave subscriptions or timers dangling.
- **Do NOT test implementation details** (e.g. private methods). Test observable behavior and outputs.
- **HTTP:** Use `HttpClientTestingModule` and `HttpTestingController` to verify requests and flush responses; do not hit a real API.

## Coverage and CI

- **Tests MUST pass before push.** Do not commit code that breaks existing tests.
- **When adding features,** add or update tests so that new logic is covered. Do not disable or skip tests to make the build pass.
