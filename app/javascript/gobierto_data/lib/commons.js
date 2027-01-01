import * as htmlToImage from 'html-to-image';

export const baseUrl = `${location.origin}/api/v1/data`

//TODO: extract handleOutsideClick outside directive
export const closableMixin = {
  directives: {
    closable : {
      beforeMount (el, { instance, value: { handler, exclude } }) {
        el.handleOutsideClick = (e) => {
          e.stopPropagation()
          let clickedOnExcludedEl = false
          exclude.forEach(refName => {
            if (!clickedOnExcludedEl ) {
              const excludedEl = instance.$refs[refName]
              if (excludedEl !== undefined) {
                clickedOnExcludedEl = excludedEl.contains(e.target)
              }
            }
          })
          if (!el.contains(e.target) && !clickedOnExcludedEl) {
            instance[handler]()
          }
        }
        document.addEventListener('click', el.handleOutsideClick)
        document.addEventListener('touchstart', el.handleOutsideClick)
      },
      unmounted (el) {
        document.removeEventListener('click', el.handleOutsideClick)
        document.removeEventListener('touchstart', el.handleOutsideClick)
      }
    }
  }
}

export const sqlKeywords = [
  {
    className: "sql",
    text: "ALTER"
  },
  {
    className: "sql",
    text: "AND"
  },
  {
    className: "sql",
    text: "AS"
  },
  {
    className: "sql",
    text: "ASC"
  },
  {
    className: "sql",
    text: "BETWEEN"
  },
  {
    className: "sql",
    text: "BY"
  },
  {
    className: "sql",
    text: "COUNT"
  },
  {
    className: "sql",
    text: "CREATE"
  },
  {
    className: "sql",
    text: "DELETE"
  },
  {
    className: "sql",
    text: "DESC"
  },
  {
    className: "sql",
    text: "DISTINCT"
  },
  {
    className: "sql",
    text: "DROP"
  },
  {
    className: "sql",
    text: "FROM"
  },
  {
    className: "sql",
    text: "GROUP"
  },
  {
    className: "sql",
    text: "HAVING"
  },
  {
    className: "sql",
    text: "IN"
  },
  {
    className: "sql",
    text: "INSERT"
  },
  {
    className: "sql",
    text: "INTO"
  },
  {
    className: "sql",
    text: "IS"
  },
  {
    className: "sql",
    text: "JOIN"
  },
  {
    className: "sql",
    text: "LIKE"
  },
  {
    className: "sql",
    text: "NOT"
  },
  {
    className: "sql",
    text: "ON"
  },
  {
    className: "sql",
    text: "OR"
  },
  {
    className: "sql",
    text: "ORDER"
  },
  {
    className: "sql",
    text: "SELECT"
  },
  {
    className: "sql",
    text: "SET"
  },
  {
    className: "sql",
    text: "TABLE"
  },
  {
    className: "sql",
    text: "UNION"
  },
  {
    className: "sql",
    text: "UPDATE"
  },
  {
    className: "sql",
    text: "VALUES"
  },
  {
    className: "sql",
    text: "WHERE"
  },
  {
    className: "sql",
    text: "LIMIT"
  }
]

export const convertVizToImgMixin = {
  methods: {
    data() {
      return {
        imageApi: null,
        saveLoader: false
      }
    },
    convertVizToImg(node, cb) {
      htmlToImage.toPng(node)
        .then(function (dataUrl) {
          this.saveLoader = true
          this.imageApi = dataUrl
          cb()
        }.bind(this))
        .catch(function (error) {
          console.error('oops, something went wrong!', error);
        });
    },
  }
}
