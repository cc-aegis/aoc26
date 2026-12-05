use crate::button::Button;
use crate::lexer::Lexer;
use crate::parser::Parser;
use std::collections::HashSet;

mod button;
mod error;
mod lexer;
mod parser;
mod token;

fn main() {
    // TODO: format error
    let buttons = Parser::new(Lexer::new(include_str!("../data.txt")))
        .into_iter()
        .collect::<Result<Vec<_>, _>>()
        .unwrap();

    let mut collection = HashSet::new();
    search(0, &buttons, 3, &mut collection);
    println!("{}", collection.into_iter().sum::<usize>());

    let mut collection = HashSet::new();
    search_within_limit(0, &buttons, &mut collection);
    println!("{}", collection.into_iter().sum::<usize>());
}

fn search(curr: usize, buttons: &[Button], search_depth: usize, collection: &mut HashSet<usize>) {
    collection.insert(curr);

    if search_depth == 0 {
        return;
    }

    for button in buttons {
        search(button.apply(curr), buttons, search_depth - 1, collection)
    }
}

fn search_within_limit(curr: usize, buttons: &[Button], collection: &mut HashSet<usize>) {
    if !collection.insert(curr) {
        return; // no new addition
    }

    for button in buttons {
        search_within_limit(button.apply_with_limit(curr), buttons, collection);
    }
}