#[derive(Debug)]
pub enum Button {
    Append(u8),
    Multiply(u8),
    Divide(u8),
    Replace(u8, u8),
    Oct,
    Bksp,
}

impl Button {
    pub fn apply(&self, number: usize) -> usize {
        match self {
            Button::Append(last) => number * 10 + *last as usize,
            Button::Multiply(factor) => number * *factor as usize,
            Button::Divide(divisor) => number / *divisor as usize,
            Button::Replace(a, b) => number
                .to_string()
                .replace(&a.to_string(), &b.to_string())
                .parse()
                .unwrap(),
            Button::Oct => format!("{number:o}").parse().unwrap_or(0),
            Button::Bksp => number / 10,
        }
    }

    pub fn apply_with_limit(&self, number: usize) -> usize {
        match self.apply(number) {
            result@0..10_000 => result,
            _ => number
        }
    }
}
