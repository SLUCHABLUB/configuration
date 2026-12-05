# Makes a key binding for the emacs mode, which is the mode in use.
def key-binding [name: string, modifier: string, keycode: string, event: any]: nothing -> record {
    { name: $name, modifier: $modifier, keycode: $keycode, mode: emacs, event: $event }
}

$env.config.keybindings ++= [
    # Control + Letters
    (key-binding select_all control char_a { edit: SelectAll })
    (key-binding delete_line control char_d { edit: CutCurrentLine })
    (key-binding find_in_history control char_f { send: Menu, name: history_menu })
    (key-binding comment_out control char_k [
        { edit: MoveToStart }
        { edit: InsertString, value: "# " }
        { send: Submit }
    ])
    (key-binding clear control char_l { send: ClearScrollback })
    (key-binding quit control char_q { send: ExecuteHostCommand, cmd: "print ''; exit" })
    (key-binding redo control char_y { edit: Redo })
    (key-binding undo control char_z { edit: Undo })

    # Shift + Arrows
    (key-binding select_up shift up { edit: MoveLineUp, select: true })
    (key-binding select_down shift down { edit: MoveLineDown, select: true })
    (key-binding select_left shift left { edit: MoveLeft, select: true })
    (key-binding select_right shift right { edit: MoveRight, select: true })

    # Control + Arrows
    # Kitty uses control + up and down for scrolling.
    (key-binding move_to_line_start control left { edit: MoveToLineStart })
    (key-binding move_to_line_end control right { edit: MoveToLineEnd })

    # Control + Shift + Arrows
    (key-binding select_to_start control_shift up { edit: MoveToStart, select: true })
    (key-binding select_to_end control_shift down { edit: MoveToEnd, select: true })
    (key-binding select_to_line_start control_shift left { edit: MoveToLineStart, select: true })
    (key-binding select_to_line_end control_shift right { edit: MoveToLineEnd, select: true })

    # Alt + Arrows
    (key-binding move_word_left alt left { edit: MoveWordLeft })
    (key-binding move_word_right alt right { edit: MoveWordRightEnd })

    # Alt + Shift + Arrows
    (key-binding select_word_left alt_shift left { edit: MoveWordLeft, select: true })
    (key-binding select_word_right alt_shift right { edit: MoveWordRightEnd, select: true })

    # Backspace
    (key-binding delete_word_left alt backspace { edit: BackspaceWord })
    (key-binding delete_to_line_start control backspace { edit: CutFromLineStart })

    # Shift + Backspace
    (key-binding delete_right shift backspace { edit: Delete })
    (key-binding delete_word_right alt_shift backspace { edit: DeleteWord })
    (key-binding delete_to_line_end control_shift backspace { edit: CutToLineEnd })

    # Delete (acts as shift + backspace)
    (key-binding delete_right_with_delete none delete { edit: Delete })
    (key-binding delete_word_right_with_delete alt delete { edit: DeleteWord })
    (key-binding delete_to_line_end_with_delete control delete { edit: CutToLineEnd })

    # Other
    (key-binding insert_newline shift enter { edit: InsertNewline })
]
