// A stand-in widget that nests through `child`.
class Box {
  const Box({this.child});

  final Box? child;
}

abstract class SingleChildWrapper {
  Box buildWithChild(Box? child);
}

class DeepWrapper extends SingleChildWrapper {
  // expect_lint: max_widget_nesting
  @override
  Box buildWithChild(Box? child) => Box(
    child: Box(
      child: Box(
        child: Box(
          child: Box(
            child: Box(
              child: Box(
                child: Box(child: Box(child: child)),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class ShallowWrapper extends SingleChildWrapper {
  // Good: within the depth limit.
  @override
  Box buildWithChild(Box? child) => Box(child: Box(child: child));
}
