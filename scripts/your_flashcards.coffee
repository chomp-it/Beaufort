
$ = (id) -> document.getElementById id
getDecks = -> JSON.parse localStorage.getItem "decks"

flashcardsContainer = $ "your-flashcards-container"

foundFlashcards = getDecks()

if foundFlashcards is null
  h3 = document.createElement "h3"
  h3.className = "psuedoparagraph"
  h3.innerHTML = "You don't have any saved flashcards yet.
<br><br>
  You can add a new deck by <br>
  clicking the 'Save this deck to your flashcards' button <br>
  in the deck viewer."
  flashcardsContainer.appendChild h3
else
  for deckName, cards of foundFlashcards
    do (deckName, cards) ->
      h2           = document.createElement "h2"
      h2.innerHTML = deckName
      flashcardsContainer.appendChild h2

      button           = document.createElement "button"
      button.innerHTML = "Delete this deck"
      # delete deck when clicked
      button.addEventListener "click", ->
        decks = getDecks()
        delete decks[deckName]
        localStorage.setItem "decks", JSON.stringify decks
        window.location.reload()
      flashcardsContainer.appendChild button

      for card in cards
        question           = document.createElement "p"
        question.innerHTML = card.question
        flashcardsContainer.appendChild question

        answer           = document.createElement "p"
        answer.innerHTML = card.answer
        flashcardsContainer.appendChild answer
